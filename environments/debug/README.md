# debug

The usual tools of an SRE, in one image, to investigate without installing anything. It weighs about 1.5 GB.

| Need | Programs |
|---|---|
| Download | `curl` `wget` `aria2c` `rsync` `ssh` |
| Kubernetes | `kubectl` `helm` `k9s` `stern` `kustomize` |
| Container images | `crane` `skopeo` `dive` `cosign` |
| Network | `dig` `ping` `mtr` `tracepath` `nc` `socat` `nmap` `tcpdump` `ngrep` `iperf3` `ip` `ss` `ethtool` `conntrack` `whois` |
| HTTP and gRPC services | `hey` `grpcurl` |
| Databases | `psql` `pg_dump` `mariadb` `mariadb-dump` `sqlite3` `valkey-cli` |
| Data and text | `jq` `yq` `yamllint` `rg` `fd` `fzf` `gawk` `sed` `diff` `patch` `less` `bat` |
| Processes | `ps` `htop` `lsof` `strace` |
| Files and archives | `file` `find` `tree` `tar` `gzip` `xz` `zstd` `zip` `unzip` `restic` |
| Secrets and certificates | `openssl` `gpg` `age` `sops` |
| Work | `bash` `tmux` `vim` `nano` `make` `git` `gh` `python3` |

`valkey-cli` also speaks to Redis, and `mariadb` to MySQL.

## Use

On your machine, with the current folder:

```sh
docker run --rm -it -v "$PWD:/workspace" docker.io/shanisma/pnex-env-debug:<version>
```

Add `--user "$(id -u)"` to write in that folder.

In a cluster of yours:

```sh
kubectl run debug --rm -it --restart=Never --image=docker.io/shanisma/pnex-env-debug:<version>
```

It runs as user 65532. `tcpdump`, `ngrep`, `mtr` and `conntrack` need more:
`docker run --user 0 --cap-add NET_ADMIN --cap-add NET_RAW`.

**Danger:** PNeX never runs this image beside a customer's pod: a shell there could run any command.
An outpost gets a tool image, which holds one program.
