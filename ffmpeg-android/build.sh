#!/bin/bash
# Builds the command line tools that the Android app runs: ffmpeg, ffprobe and qjs (QuickJS-ng).
# Runs inside the image of the Dockerfile in this folder. Usage: build.sh <arm64-v8a|x86_64> <output folder> [<licenses folder>]
set -euo pipefail

abi=$1 output=$2 licenses=${3:-/tmp/licenses} api=26
case $abi in
    arm64-v8a) arch=aarch64 triple=aarch64-linux-android vpx_target=arm64-android-gcc ;;
    x86_64) arch=x86_64 triple=x86_64-linux-android vpx_target=x86_64-android-gcc ;;
    *) echo "Unsupported ABI: $abi" >&2; exit 1 ;;
esac

toolchain=$ANDROID_NDK/toolchains/llvm/prebuilt/linux-x86_64/bin
export CC=$toolchain/$triple$api-clang CXX=$toolchain/$triple$api-clang++
export AR=$toolchain/llvm-ar RANLIB=$toolchain/llvm-ranlib STRIP=$toolchain/llvm-strip NM=$toolchain/llvm-nm
# Android 15 and later may use 16 KB memory pages.
page_size=-Wl,-z,max-page-size=16384
work=/tmp/$abi prefix=/tmp/$abi/prefix
mkdir -p "$work" "$prefix" "$output/$abi"
jobs=$(nproc)

cp -r /src/lame "$work/lame"
cd "$work/lame"
./configure --host=$triple --prefix="$prefix" --disable-shared --enable-static --disable-frontend --disable-decoder \
    CFLAGS="-O2 -fPIC" > /dev/null
make -j"$jobs" > /dev/null 2>&1
make install > /dev/null

cmake -S /src/mbedtls -B "$work/mbedtls" -DCMAKE_TOOLCHAIN_FILE="$ANDROID_NDK/build/cmake/android.toolchain.cmake" \
    -DANDROID_ABI=$abi -DANDROID_PLATFORM=android-$api -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$prefix" \
    -DENABLE_TESTING=OFF -DENABLE_PROGRAMS=OFF > /dev/null
cmake --build "$work/mbedtls" -j"$jobs" --target install > /dev/null

# mbedTLS has no default certificates, and the HLS reader does not pass -ca_file on to its segments.
sed -i 's|^    if (shr->ca_file) {|    if (!shr->ca_file \&\& getenv("SSL_CERT_FILE"))\n        shr->ca_file = av_strdup(getenv("SSL_CERT_FILE"));\n&|' \
    /src/ffmpeg/libavformat/tls_mbedtls.c
grep -q SSL_CERT_FILE /src/ffmpeg/libavformat/tls_mbedtls.c

cmake -S /src/opus -B "$work/opus" -DCMAKE_TOOLCHAIN_FILE="$ANDROID_NDK/build/cmake/android.toolchain.cmake" \
    -DANDROID_ABI=$abi -DANDROID_PLATFORM=android-$api -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$prefix" > /dev/null
cmake --build "$work/opus" -j"$jobs" --target install > /dev/null

mkdir "$work/libvpx"
cd "$work/libvpx"
LD=$CXX /src/libvpx/configure --target=$vpx_target --prefix="$prefix" --enable-pic --disable-vp8 --disable-vp9-decoder \
    --disable-examples --disable-tools --disable-docs --disable-unit-tests > configure.log 2>&1 || { tail -n 25 configure.log; exit 1; }
make -j"$jobs" install > make.log 2>&1 || { tail -n 30 make.log; exit 1; }

cp -r /src/x264 "$work/x264"
cd "$work/x264"
[ $abi = x86_64 ] && export AS=nasm
STRINGS=$toolchain/llvm-strings ./configure --host=$triple --prefix="$prefix" --enable-static --enable-pic \
    --disable-cli --disable-opencl > configure.log 2>&1 || { tail -n 25 configure.log config.log; exit 1; }
make -j"$jobs" install > make.log 2>&1 || { tail -n 30 make.log; exit 1; }
unset AS

mkdir "$work/ffmpeg"
cd "$work/ffmpeg"
export PKG_CONFIG_LIBDIR=$prefix/lib/pkgconfig
# x264 makes the result GPL version 3, like the FFmpeg of the Windows app. The encoders of the phone are not used
# because some of them produce damaged files.
/src/ffmpeg/configure --prefix="$prefix" --target-os=android --arch=$arch --enable-cross-compile \
    --cc="$CC" --cxx="$CXX" --ar="$AR" --ranlib="$RANLIB" --strip="$STRIP" --nm="$NM" \
    --pkg-config=pkg-config --pkg-config-flags=--static \
    --extra-cflags="-I$prefix/include" --extra-ldflags="-L$prefix/lib $page_size" \
    --enable-version3 --enable-gpl --enable-libmp3lame --enable-libopus --enable-libvpx --enable-libx264 --enable-mbedtls \
    --disable-doc --disable-debug --disable-ffplay --disable-avdevice --disable-vulkan --enable-pic \
    > configure.log || { tail -n 5 configure.log; tail -n 25 ffbuild/config.log; exit 1; }
make -j"$jobs" ffmpeg ffprobe > make.log 2>&1 || { tail -n 30 make.log; exit 1; }

"$CC" -O2 -D_GNU_SOURCE -DQUICKJS_NG_BUILD -DQJS_BUILD_LIBC $page_size -o qjs \
    /src/quickjs/{qjs,quickjs-libc,quickjs,libregexp,libunicode,dtoa}.c /src/quickjs/gen/{repl,standalone}.c -lm

# Android only lets apps run files that are packaged as native libraries.
for tool in ffmpeg ffprobe qjs; do
    "$STRIP" -o "$output/$abi/lib$tool.so" $tool
done
mkdir -p "$licenses"
cp /src/ffmpeg/COPYING.GPLv3 "$licenses/FFmpeg.txt"
cp /src/x264/COPYING "$licenses/x264.txt"
cp /src/lame/COPYING "$licenses/LAME.txt"
cat /src/libvpx/{LICENSE,PATENTS} > "$licenses/libvpx.txt"
cp /src/opus/COPYING "$licenses/Opus.txt"
cp /src/mbedtls/LICENSE "$licenses/Mbed TLS.txt"
cp /src/quickjs/LICENSE "$licenses/QuickJS-ng.txt"
ls -l "$output/$abi"
