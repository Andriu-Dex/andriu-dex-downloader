FROM debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates curl unzip make cmake perl python3 pkg-config xz-utils git file \
    && rm -rf /var/lib/apt/lists/*

ENV ANDROID_NDK=/opt/android-ndk
RUN curl -fsSL https://dl.google.com/android/repository/android-ndk-r29-linux.zip -o /tmp/ndk.zip \
    && unzip -q /tmp/ndk.zip -d /opt && mv /opt/android-ndk-r29 $ANDROID_NDK && rm /tmp/ndk.zip

RUN mkdir -p /src/lame \
    && git clone -q --depth 1 --branch n9.0.3 https://github.com/FFmpeg/FFmpeg.git /src/ffmpeg \
    && git clone -q --depth 1 --branch v3.6.5 --recurse-submodules --shallow-submodules https://github.com/Mbed-TLS/mbedtls.git /src/mbedtls \
    && git clone -q --depth 1 --branch v0.19.0 https://github.com/quickjs-ng/quickjs.git /src/quickjs \
    && curl -fsSL https://downloads.sourceforge.net/project/lame/lame/3.100/lame-3.100.tar.gz -o /tmp/lame.tar.gz \
    && echo "ddfe36cab873794038ae2c1210557ad34857a4b6bdc515785d1da9e175b1da1e  /tmp/lame.tar.gz" | sha256sum -c \
    && tar xzf /tmp/lame.tar.gz -C /src/lame --strip-components=1

# FFmpeg compiles some helpers for the build machine.
RUN apt-get update && apt-get install -y --no-install-recommends gcc libc6-dev nasm && rm -rf /var/lib/apt/lists/*

RUN git clone -q --depth 1 --branch v1.17.0 https://chromium.googlesource.com/webm/libvpx /src/libvpx \
    && git clone -q --depth 1 --branch v1.6.1 https://github.com/xiph/opus.git /src/opus \
    && git clone -q --branch stable https://code.videolan.org/videolan/x264.git /src/x264 \
    && git -C /src/x264 checkout -q b35605ace3ddf7c1a5d67a2eb553f034aef41d55

COPY build.sh /usr/local/bin/build.sh
