# pnex-images

Images ready to use with [PNeX](https://github.com/Pnex/pnex-rs): the tools of its outposts,
the environments of its coding agents, and its stations.

On Docker Hub, a tool is `shanisma/pnex-tool-<name>` and an environment is
`shanisma/pnex-env-<name>`, and a station is `shanisma/pnex-station-<flavor>`. The [published versions](https://hub.docker.com/u/shanisma) are there:
an image of this repository is published only when someone asks for it.

## Which image

**To investigate by hand, take `debug`.** It holds about 60 programs: `curl`, `wget`, `aria2c`,
`kubectl`, `helm`, `k9s`, `dig`, `tcpdump`, `psql`, `jq`… The [full list](environments/debug/README.md).

```sh
docker run --rm -it -v "$PWD:/workspace" docker.io/shanisma/pnex-env-debug:<version>
```

**For an outpost, take a tool.** Its image holds one static program and no shell.

| Tool | Version | For |
|---|---|---|
| [`crane`](tools/crane) | 0.22.1 | The images of a registry, without Docker |
| [`ffprobe`](tools/ffprobe) | 9.1 | The codec, size and duration of a media file |
| [`grpcurl`](tools/grpcurl) | 1.9.4 | gRPC services |
| [`helm`](tools/helm) | 4.3.3 | Charts and releases |
| [`jq`](tools/jq) | 1.8.2 | JSON |
| [`kubectl`](tools/kubectl) | 1.38.0 | Kubernetes |
| [`rclone`](tools/rclone) | 1.76.1 | Remote storage |
| [`restic`](tools/restic) | 0.20.0 | Encrypted backups |
| [`yq`](tools/yq) | 4.55.1 | YAML |

**For a coding agent, take the environment of its language.**

| Environment | Holds |
|---|---|
| `node` | Node.js 26, npm |
| `python` | Python 3.13, uv |

`node` and `python` also hold bash, curl, git, jq and ripgrep. They have no C compiler: a package
without a prebuilt binary needs an image of your own, with one of these as its base.

**For a station, take its flavor.** A station is a permanent pod that runs a graphic application
without an API. A person uses it from PNeX through a VNC view.

| Station | Holds |
|---|---|
| [`firefox`](stations/firefox) | Firefox ESR, the PNeX extension from `/opt/pnex/extension.xpi`, a PNeX home page |

A station serves its screen by VNC on the Unix socket `PNEX_VNC_SOCKET` (`/tmp/vnc.sock`), with no
TCP port and no password: only the relay of the same pod reaches it. Its profile is in `/profile`,
on a volume, so the account stays signed in after a restart. It needs `/dev/shm` of 512 MiB.

The station runs Firefox ESR from Mozilla, pinned by checksum, so the PNeX extension installs
unsigned. Its licences and sources are in `/usr/share/licenses/pnex-station/NOTICE`.

## Use

Pin an image by digest, never by tag.

Copy a tool into an image of your own:

```dockerfile
COPY --from=docker.io/shanisma/pnex-tool-rclone@sha256:<digest> /rclone /opt/tools/rclone
```

An environment runs as user 65532, with a read-only root filesystem. It writes only in `/workspace`
and `/tmp`.

## Rules

- A tool comes from its publisher, with its checksum in the Dockerfile. When the publisher gives
  only a source, it is built here from that signed source. Its image holds nothing else
  but its licence and, when it needs them, root certificates.
- An environment installs Wolfi packages on a base pinned by digest. Its packages move at each build:
  the digest of the published image is the only pin.
- A licence that forbids redistribution keeps a program out.

## Add a tool

- **One static program that an outpost may run:** copy the folder of a tool, such as `tools/yq`. Put
  the checksums of the publisher in the `Dockerfile` and those of the program in the `README.md`.
  Add it to the list of `publish.yml` and to the table above.
- **Anything else:** add its Wolfi package to `environments/debug/Dockerfile`, and its command to the
  README next to it. The test checks that each command of that list is in the image.

## Test

`./test.sh` builds every image, then runs it under the limits of a PNeX sandbox. It needs Docker.

CI runs it on amd64 and on arm64.

## Publish

Start the `Publish` workflow on `main`, with an image and its version: the one of the tool, or the
date of the day for an environment, such as `2026.12.24`. It runs the tests, then pushes both
architectures with their SBOM, and signs the image. A published version never changes.

Check a signature:

```sh
cosign verify docker.io/shanisma/pnex-tool-ffprobe:9.1 \
  --certificate-identity https://github.com/Pnex/pnex-images/.github/workflows/publish.yml@refs/heads/main \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com
```
