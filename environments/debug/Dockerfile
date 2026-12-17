# Analysis of an incident, inside the sandbox of an agent. Never run it beside a customer's pod.
FROM cgr.dev/chainguard/wolfi-base@sha256:349d1adbd25aa286f696c7b98fecf82e61949dffb6bc10f408958125ef678464
RUN apk add --no-cache bash bind-tools curl git jq openssl postgresql-18-client python-3.13 ripgrep valkey-cli
USER 65532:65532
ENV HOME=/tmp
WORKDIR /workspace
CMD ["/bin/bash"]
