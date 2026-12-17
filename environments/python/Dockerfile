# Python project: virtual environment, install, test. uv never downloads another Python.
FROM cgr.dev/chainguard/wolfi-base@sha256:349d1adbd25aa286f696c7b98fecf82e61949dffb6bc10f408958125ef678464
RUN apk add --no-cache bash curl git jq python-3.13 ripgrep uv
USER 65532:65532
ENV HOME=/tmp UV_PYTHON_DOWNLOADS=never
WORKDIR /workspace
CMD ["/bin/bash"]
