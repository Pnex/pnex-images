# ffprobe, alone. Built here: FFmpeg publishes only its source, whose signature by the FFmpeg
# release key (FCF9 86EA 15E6 E293 A564 4F10 B432 2F04 D676 58D8) was checked for this checksum.
# It reads the headers of one file over plain HTTP: no decoder, no TLS, no playlist, no output.
FROM --platform=$BUILDPLATFORM alpine@sha256:469c9ea410b9215eaee7976ba6c0639039b444be8e5d638f7abbada189971eb2 AS build
ARG TARGETARCH
# Cross-compiled: the machine that builds needs no emulator.
RUN case "$TARGETARCH" in amd64) echo x86_64 ;; arm64) echo aarch64 ;; *) exit 1 ;; esac > /arch \
  && apk add --no-cache clang lld llvm make musl-dev \
  && apk add --no-cache --no-scripts --initdb --root /target --arch "$(cat /arch)" \
       --keys-dir "/usr/share/apk/keys/$(cat /arch)" --repositories-file /etc/apk/repositories musl-dev linux-headers gcc
ADD --checksum=sha256:1a4d394ae63d190a526cd052eb4415c156b5c5e2df37efab41a7de0b8fde2433 https://ffmpeg.org/releases/ffmpeg-9.1.tar.xz /src.tar.xz
RUN mkdir /src && tar -xf /src.tar.xz -C /src --strip-components=1
WORKDIR /src
RUN ./configure --enable-cross-compile --target-os=linux --arch="$(cat /arch)" --host-cc=clang \
      --cc="clang --target=$(cat /arch)-alpine-linux-musl --sysroot=/target" --ld="clang --target=$(cat /arch)-alpine-linux-musl --sysroot=/target -fuse-ld=lld" \
      --ar=llvm-ar --nm=llvm-nm --ranlib=llvm-ranlib --strip=llvm-strip \
      --disable-everything --disable-autodetect --disable-doc --disable-debug --disable-x86asm \
      --disable-ffmpeg --disable-ffplay --disable-avdevice --disable-avfilter --disable-swscale \
      --extra-ldflags=-static --enable-small \
      --enable-protocol=http,tcp \
      --enable-demuxer=mov,matroska,avi,mpegts,mpegps,flv,asf,ogg,wav,mp3,aac,flac,gif,image_jpeg_pipe,image_png_pipe,image_webp_pipe \
      --enable-parser=h264,hevc,av1,vp8,vp9,mpeg4video,mpegvideo,aac,ac3,opus,mpegaudio,flac,mjpeg,png,webp,gif \
  && make -j"$(nproc)" ffprobe && llvm-strip ffprobe && install -D -m 0555 ffprobe /out/ffprobe \
  && install -D -m 0444 COPYING.LGPLv2.1 /out/licenses/ffprobe

FROM scratch
COPY --from=build /out/ /
USER 65532:65532
ENTRYPOINT ["/ffprobe"]
