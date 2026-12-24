# crane, alone. Checksums: `checksums.txt` of the GitHub release v0.22.1.
FROM --platform=$BUILDPLATFORM cgr.dev/chainguard/wolfi-base@sha256:349d1adbd25aa286f696c7b98fecf82e61949dffb6bc10f408958125ef678464 AS fetch
ARG TARGETARCH
ADD --checksum=sha256:0ab7a1d6932a213aed964ce97666c3077fe691c8606413674a8b3e0b9ec4cda0 https://github.com/google/go-containerregistry/releases/download/v0.22.1/go-containerregistry_Linux_x86_64.tar.gz /amd64.tar.gz
ADD --checksum=sha256:898c0cff975f898a33e8c4580bdafb0e7c02c7faa33374e946762f97c4ab7110 https://github.com/google/go-containerregistry/releases/download/v0.22.1/go-containerregistry_Linux_arm64.tar.gz /arm64.tar.gz
ADD --checksum=sha256:58d1e17ffe5109a7ae296caafcadfdbe6a7d176f0bc4ab01e12a689b0499d8bd https://raw.githubusercontent.com/google/go-containerregistry/v0.22.1/LICENSE /out/licenses/crane
RUN tar -xzf "/$TARGETARCH.tar.gz" -C /tmp "crane" && install -D -m 0555 "/tmp/crane" /out/crane && chmod 0444 /out/licenses/crane

FROM scratch
COPY --from=fetch /out/ /
COPY --from=fetch /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/
USER 65532:65532
ENTRYPOINT ["/crane"]
