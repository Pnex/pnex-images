# grpcurl, alone. Checksums: `grpcurl_1.9.4_checksums.txt` of the GitHub release.
FROM --platform=$BUILDPLATFORM cgr.dev/chainguard/wolfi-base@sha256:349d1adbd25aa286f696c7b98fecf82e61949dffb6bc10f408958125ef678464 AS fetch
ARG TARGETARCH
ADD --checksum=sha256:97e13d58d2733a0e62cd2571d1d5f0c02823f0d25282f08bddedf1ad9c5d1736 https://github.com/fullstorydev/grpcurl/releases/download/v1.9.4/grpcurl_1.9.4_linux_x86_64.tar.gz /amd64.tar.gz
ADD --checksum=sha256:ad66227d90631da5428b4a5ccf28d63846f0f15649d8b2367df044a59edbb617 https://github.com/fullstorydev/grpcurl/releases/download/v1.9.4/grpcurl_1.9.4_linux_arm64.tar.gz /arm64.tar.gz
ADD --checksum=sha256:fbe6800da231ed7f2bbef5979393fec7531e970865548cb6fcaa2ddc1ae973c1 https://raw.githubusercontent.com/fullstorydev/grpcurl/v1.9.4/LICENSE /out/licenses/grpcurl
RUN tar -xzf "/$TARGETARCH.tar.gz" -C /tmp "grpcurl" && install -D -m 0555 "/tmp/grpcurl" /out/grpcurl && chmod 0444 /out/licenses/grpcurl

FROM scratch
COPY --from=fetch /out/ /
COPY --from=fetch /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/
USER 65532:65532
ENTRYPOINT ["/grpcurl"]
