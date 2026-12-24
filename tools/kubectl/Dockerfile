# kubectl, alone. Checksums: `kubectl.sha256` next to each file on dl.k8s.io.
FROM --platform=$BUILDPLATFORM cgr.dev/chainguard/wolfi-base@sha256:349d1adbd25aa286f696c7b98fecf82e61949dffb6bc10f408958125ef678464 AS fetch
ARG TARGETARCH
ADD --checksum=sha256:1926169e7cc6b4db41157ea544fb523ef2bf610602d2685839e5628fea9c6cdd https://dl.k8s.io/release/v1.38.0/bin/linux/amd64/kubectl /amd64
ADD --checksum=sha256:221b7e17e75568a6b65f8c73e8c2db5392784c0083328b83e9c80e603817eee0 https://dl.k8s.io/release/v1.38.0/bin/linux/arm64/kubectl /arm64
ADD --checksum=sha256:cfc7749b96f63bd31c3c42b5c471bf756814053e847c10f3eb003417bc523d30 https://raw.githubusercontent.com/kubernetes/kubernetes/v1.38.0/LICENSE /out/licenses/kubectl
RUN install -D -m 0555 "/$TARGETARCH" /out/kubectl && chmod 0444 /out/licenses/kubectl

FROM scratch
COPY --from=fetch /out/ /
USER 65532:65532
ENTRYPOINT ["/kubectl"]
