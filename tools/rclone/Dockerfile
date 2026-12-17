# rclone, alone. Checksums: https://downloads.rclone.org/v1.76.1/SHA256SUMS (signed by the rclone key).
FROM --platform=$BUILDPLATFORM cgr.dev/chainguard/wolfi-base@sha256:349d1adbd25aa286f696c7b98fecf82e61949dffb6bc10f408958125ef678464 AS fetch
ARG TARGETARCH
ADD --checksum=sha256:76e009a1d5d9325eeec3f9e0f6140c48f7b06a8cc66cec4d8ce8f1024ffa6c31 https://downloads.rclone.org/v1.76.1/rclone-v1.76.1-linux-amd64.zip /amd64.zip
ADD --checksum=sha256:3eef4b7ed3f71f9d8c37ab63939caafb35f61441819bb91c53b4ce5c1181c698 https://downloads.rclone.org/v1.76.1/rclone-v1.76.1-linux-arm64.zip /arm64.zip
ADD --checksum=sha256:8cd2e9e750b90a04b7d82dbbca3930c696ae0309d7c10464f90a44f45754cd04 https://raw.githubusercontent.com/rclone/rclone/v1.76.1/COPYING /out/licenses/rclone
RUN unzip -q "/$TARGETARCH.zip" -d /tmp && install -D -m 0555 /tmp/rclone-*/rclone /out/rclone && chmod 0444 /out/licenses/rclone

FROM scratch
COPY --from=fetch /out/ /
COPY --from=fetch /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/
USER 65532:65532
ENTRYPOINT ["/rclone"]
