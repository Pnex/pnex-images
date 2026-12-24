# restic, alone. Checksums: `SHA256SUMS` of the GitHub release v0.20.0.
FROM --platform=$BUILDPLATFORM cgr.dev/chainguard/wolfi-base@sha256:349d1adbd25aa286f696c7b98fecf82e61949dffb6bc10f408958125ef678464 AS fetch
ARG TARGETARCH
ADD --checksum=sha256:0ccd9fa7885074a24603b051e01bf9bd8b5e45d6a1791e9d9887e9e9372107f7 https://github.com/restic/restic/releases/download/v0.20.0/restic_0.20.0_linux_amd64.bz2 /amd64.bz2
ADD --checksum=sha256:1188daded239bccb5952a01d2ad33e77a0d3dc34f9d9fc1e7fdda618d44938ef https://github.com/restic/restic/releases/download/v0.20.0/restic_0.20.0_linux_arm64.bz2 /arm64.bz2
ADD --checksum=sha256:6f08a01a9fab5b24e139a09f15cc24a73087c7bc09e3bacf099fdf2d767bf897 https://raw.githubusercontent.com/restic/restic/v0.20.0/LICENSE /out/licenses/restic
RUN bunzip2 -c "/$TARGETARCH.bz2" > /restic && install -D -m 0555 /restic /out/restic && chmod 0444 /out/licenses/restic

FROM scratch
COPY --from=fetch /out/ /
COPY --from=fetch /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/
USER 65532:65532
ENTRYPOINT ["/restic"]
