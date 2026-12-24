# yq, alone. Checksums: `checksums-bsd` of the GitHub release v4.55.1.
FROM --platform=$BUILDPLATFORM cgr.dev/chainguard/wolfi-base@sha256:349d1adbd25aa286f696c7b98fecf82e61949dffb6bc10f408958125ef678464 AS fetch
ARG TARGETARCH
ADD --checksum=sha256:6e92be74575f4a03255b0aff9f7fcba37071a26c955387d4f62ca21ed4e190e9 https://github.com/mikefarah/yq/releases/download/v4.55.1/yq_linux_amd64 /amd64
ADD --checksum=sha256:69d0349df0e6b6bcedc7261d4672c09169505fbbbce277e4a20dcec8ee7580e9 https://github.com/mikefarah/yq/releases/download/v4.55.1/yq_linux_arm64 /arm64
ADD --checksum=sha256:697db34dabb21562fe84487a2ccd031fbd45382b89c2cbdec8ef31682c486040 https://raw.githubusercontent.com/mikefarah/yq/v4.55.1/LICENSE /out/licenses/yq
RUN install -D -m 0555 "/$TARGETARCH" /out/yq && chmod 0444 /out/licenses/yq

FROM scratch
COPY --from=fetch /out/ /
USER 65532:65532
ENTRYPOINT ["/yq"]
