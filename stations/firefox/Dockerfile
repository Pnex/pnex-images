# PNeX station, firefox flavor: a screen served by VNC on a Unix socket, a window manager and
# Firefox ESR from Mozilla. The PNeX extension comes from /opt/pnex/extension.xpi, mounted by the pod.
# Firefox ESR, not the Wolfi package: the Wolfi build requires a signed extension (stations.md D1627).
ARG BASE=cgr.dev/chainguard/wolfi-base@sha256:349d1adbd25aa286f696c7b98fecf82e61949dffb6bc10f408958125ef678464

FROM ${BASE} AS fetch
ARG TARGETARCH
ARG FIREFOX=153.9.0esr
RUN apk add --no-cache curl xz
RUN case "$TARGETARCH" in \
      amd64) arch=linux-x86_64 sum=59d3245692ab4522bac50a8fe06d55e5783f95fe0bae9416bc93b113d3d8bc99 ;; \
      arm64) arch=linux-aarch64 sum=87a3d06b0737258f1722ec0453897a5a375ecd69f76aa0cee119e49b400dfdc4 ;; \
      *) echo "unsupported arch $TARGETARCH" && exit 1 ;; \
    esac \
 && curl -fsSL -o /firefox.tar.xz "https://archive.mozilla.org/pub/firefox/releases/$FIREFOX/$arch/en-US/firefox-$FIREFOX.tar.xz" \
 && echo "$sum  /firefox.tar.xz" | sha256sum -c - \
 && mkdir /opt/firefox && tar -xJf /firefox.tar.xz -C /opt/firefox --strip-components 1

FROM ${BASE}
# The libraries the Wolfi firefox package depends on, without that package.
RUN apk add --no-cache Xvfb xkbcomp xkeyboard-config x11vnc openbox feh fontconfig \
  font-noto font-noto-emoji font-noto-cjk mesa mesa-glx pciutils-libs \
  so:libgtk-3.so.0 so:libasound.so.2 so:libdbus-1.so.3 so:libX11-xcb.so.1 so:libXcomposite.so.1 \
  so:libXdamage.so.1 so:libXrandr.so.2 so:libxcb-shm.so.0 so:libcairo-gobject.so.2
COPY --from=fetch /opt/firefox /opt/firefox
COPY policies.json /opt/firefox/distribution/policies.json
COPY logo.png home.html /usr/share/pnex/
COPY NOTICE /usr/share/licenses/pnex-station/NOTICE
COPY start /usr/local/bin/pnex-station
USER 65532:65532
# The profile lives on a volume: the account stays signed in after a restart.
ENV HOME=/profile
CMD ["/usr/local/bin/pnex-station"]
