# helm, alone. Checksums: the `.sha256sum` files of get.helm.sh.
FROM --platform=$BUILDPLATFORM cgr.dev/chainguard/wolfi-base@sha256:349d1adbd25aa286f696c7b98fecf82e61949dffb6bc10f408958125ef678464 AS fetch
ARG TARGETARCH
ADD --checksum=sha256:6cdf79e68da335e67f615c89c9ff090ff4733dbfef5ee8fd5f93ffbdd7460656 https://get.helm.sh/helm-v4.3.3-linux-amd64.tar.gz /amd64.tar.gz
ADD --checksum=sha256:4df87b2eb63600185b960efb3eb16524e4cc50a0165555943639fae4ca462637 https://get.helm.sh/helm-v4.3.3-linux-arm64.tar.gz /arm64.tar.gz
ADD --checksum=sha256:881467e52efeb1807406134b0ec04b1c6f52dc9dc49382713ef9ac4e0cae42f8 https://raw.githubusercontent.com/helm/helm/v4.3.3/LICENSE /out/licenses/helm
RUN tar -xzf "/$TARGETARCH.tar.gz" -C /tmp "linux-$TARGETARCH/helm" && install -D -m 0555 "/tmp/linux-$TARGETARCH/helm" /out/helm && chmod 0444 /out/licenses/helm

FROM scratch
COPY --from=fetch /out/ /
COPY --from=fetch /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/
USER 65532:65532
ENTRYPOINT ["/helm"]
