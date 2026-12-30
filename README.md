# Andriu Dex Downloader

Programa para Windows, Linux y Android que guarda audio y video público de YouTube, Facebook, X, TikTok e Instagram (experimental).

**[Descargar la última versión](https://github.com/Andriu-Dex/andriu-dex-downloader/releases/latest)**

![Ventana del programa con un video listo para descargar](screenshot.png)

## Qué hace

- **Audio:** MP3, FLAC, WAV u original, con portada en MP3 y FLAC.
- **Video:** MP4 o WebM, con selección de resolución.
- **Playlists y Mix de YouTube:** eliges las canciones y las recibes en su propia carpeta.
- **Recorte** de un fragmento y varias descargas a la vez.
- **Carpetas a tu gusto:** una para el audio y otra para el video.
- **Actualizaciones** desde el propio programa.

## Instalar en Android

1. Desde el teléfono, descarga el archivo `AndriuDexDownloader-…-android.apk` de la [última versión](https://github.com/Andriu-Dex/andriu-dex-downloader/releases/latest).
2. Ábrelo. Android pedirá permiso para instalar aplicaciones desde el navegador: concédelo y confirma.

Los archivos quedan en **Descargas/Andriu Dex**, salvo que elijas otra carpeta. También puedes usar **Compartir** en YouTube, TikTok y las demás, y elegir Andriu Dex Downloader.

Requiere Android 10 o posterior.

## Instalar en Windows

1. Descarga el archivo `AndriuDexDownloader-…-setup.exe` de la [última versión](https://github.com/Andriu-Dex/andriu-dex-downloader/releases/latest).
2. Ábrelo y sigue los pasos. No necesita permisos de administrador ni instalar nada más.

El instalador no está firmado, así que Windows puede mostrar «Windows protegió su PC». Si lo descargaste de esta página, pulsa **Más información** y **Ejecutar de todas formas**.

Requiere Windows 10 u 11 de 64 bits.

## Usar en Linux (Ubuntu)

1. Descarga `AndriuDexDownloader-linux.AppImage` de la [última versión](https://github.com/Andriu-Dex/andriu-dex-downloader/releases/latest) y guárdalo en una carpeta tuya, por ejemplo `Aplicaciones`.
2. Haz clic derecho sobre el archivo, abre **Propiedades** y activa **Ejecutar como programa**.
3. Ábrelo con doble clic. No instala nada y se añade solo al menú de aplicaciones.

Requiere Ubuntu 22.04 o posterior de 64 bits (x86).

## Privacidad

El programa no recopila datos ni usa cuentas. Se conecta al sitio de cada enlace para buscar y descargar, y a GitHub y PyPI para buscar actualizaciones. El historial se guarda solo en tu equipo.

## Uso responsable

Descarga solo contenido propio, de dominio público, con una licencia que lo permita o con autorización de su titular. Las condiciones de estos sitios restringen las descargas, y cada persona es responsable de cumplirlas y de respetar los derechos de autor.

Este proyecto es independiente y no está afiliado a YouTube, Google, Meta, X, TikTok ni a ningún otro sitio.

## Limitaciones

Solo funciona con publicaciones públicas. Muchas de Facebook e Instagram piden iniciar sesión, y esas no se pueden descargar.

## Licencias

El programa es gratuito. Su código no es público y todos los derechos están reservados.

Incluye componentes de terceros con sus propias licencias, entre ellos [FFmpeg](https://ffmpeg.org) (GPL versión 3, [código fuente](https://github.com/FFmpeg/FFmpeg) y [compilación para Android](ffmpeg-android)), [Qt](https://www.qt.io) (LGPL versión 3), [yt-dlp](https://github.com/yt-dlp/yt-dlp) y [Deno](https://github.com/denoland/deno). Los textos completos están en la carpeta `licenses` de la instalación y, en Android y Linux, al final de la pantalla principal.
