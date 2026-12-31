# PNeX station, firefox flavor: a screen served by VNC on a Unix socket, a window manager and
# Firefox. The PNeX extension comes from /opt/pnex/extension.xpi, mounted by the pod.
FROM cgr.dev/chainguard/wolfi-base@sha256:349d1adbd25aa286f696c7b98fecf82e61949dffb6bc10f408958125ef678464
RUN apk add --no-cache firefox Xvfb xkbcomp xkeyboard-config x11vnc openbox feh fontconfig \
  font-noto font-noto-emoji font-noto-cjk
COPY policies.json /usr/lib/firefox/distribution/policies.json
COPY logo.png home.html /usr/share/pnex/
COPY start /usr/local/bin/pnex-station
USER 65532:65532
# The profile lives on a volume: the account stays signed in after a restart.
ENV HOME=/profile
CMD ["/usr/local/bin/pnex-station"]
