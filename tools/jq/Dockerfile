# jq, alone. Checksums: sha256sum.txt of the GitHub release jq-1.8.2.
FROM --platform=$BUILDPLATFORM cgr.dev/chainguard/wolfi-base@sha256:349d1adbd25aa286f696c7b98fecf82e61949dffb6bc10f408958125ef678464 AS fetch
ARG TARGETARCH
ADD --checksum=sha256:b1c22172dd303f3be49e935aa56aa48a8b7a46e0bc838b4997d3bb451495870f https://github.com/jqlang/jq/releases/download/jq-1.8.2/jq-linux-amd64 /amd64
ADD --checksum=sha256:8b85c817833814ddca00a144c33705546355afccf0cf39b188f3cdb48b852309 https://github.com/jqlang/jq/releases/download/jq-1.8.2/jq-linux-arm64 /arm64
ADD --checksum=sha256:ad2b4a266b2268939c1446979759706077421cf906a203aa188c6f396e8cfd74 https://raw.githubusercontent.com/jqlang/jq/jq-1.8.2/COPYING /out/licenses/jq
RUN install -D -m 0555 "/$TARGETARCH" /out/jq && chmod 0444 /out/licenses/jq

FROM scratch
COPY --from=fetch /out/ /
USER 65532:65532
ENTRYPOINT ["/jq"]
