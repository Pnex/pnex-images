# Node.js project: install, build, test.
FROM cgr.dev/chainguard/wolfi-base@sha256:349d1adbd25aa286f696c7b98fecf82e61949dffb6bc10f408958125ef678464
RUN apk add --no-cache bash curl git jq nodejs-26 npm ripgrep
USER 65532:65532
ENV HOME=/tmp
WORKDIR /workspace
CMD ["/bin/bash"]
