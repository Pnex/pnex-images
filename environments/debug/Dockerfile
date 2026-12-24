# The usual tools of an SRE, for an incident. PNeX runs it inside the sandbox of an agent, never
# beside a customer's pod.
FROM alpine@sha256:469c9ea410b9215eaee7976ba6c0639039b444be8e5d638f7abbada189971eb2 AS aria2
# Wolfi has no aria2: the one of Alpine comes with its own libraries, in its own folder.
RUN mkdir -p /out/etc/apk && cp -r /etc/apk/keys /etc/apk/repositories /out/etc/apk/ \
  && apk add --no-cache --no-scripts --initdb --root /out aria2 \
  && printf '#!/bin/sh\nexec /opt/aria2/lib/ld-musl-%s.so.1 --library-path /opt/aria2/lib:/opt/aria2/usr/lib /opt/aria2/usr/bin/aria2c --ca-certificate=/etc/ssl/certs/ca-certificates.crt "$@"\n' "$(uname -m)" > /aria2c \
  && chmod 0755 /aria2c

FROM cgr.dev/chainguard/wolfi-base@sha256:349d1adbd25aa286f696c7b98fecf82e61949dffb6bc10f408958125ef678464
RUN apk add --no-cache \
    bash bash-completion bat fd file findutils fzf gawk htop less lsof make nano procps python-3.13 ripgrep sed strace tmux tree vim \
    diffutils gzip patch rsync unzip xz zip zstd \
    bind-tools ca-certificates-bundle conntrack-tools curl ethtool grpcurl hey iperf3 iproute2 iputils mtr netcat-openbsd ngrep nmap openssh-client socat tcpdump wget whois \
    jq yamllint yq \
    age gpg gpg-agent openssl sops \
    crane cosign dive skopeo \
    helm k9s kubectl-1.38-default kustomize stern \
    mariadb-13.2-client mariadb-13.2-dump postgresql-18-client sqlite valkey-cli \
    gh git restic
COPY --from=aria2 /out/ /opt/aria2/
COPY --from=aria2 /aria2c /usr/local/bin/aria2c
USER 65532:65532
ENV HOME=/tmp
WORKDIR /workspace
CMD ["/bin/bash"]
