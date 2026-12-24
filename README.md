# pnex-images

Small images, ready to use with [PNeX](https://github.com/Pnex/pnex-rs): the tools of its outposts,
and the environments of its coding agents.

An image is named after its family on Docker Hub: `shanisma/pnex-tool-ffprobe` for a tool,
`shanisma/pnex-env-python` for an environment. Only tools are published for now.

| Family | Image | Holds |
|---|---|---|
| Tool: one static program, no shell | `rclone` | rclone 1.76.1 |
| | `jq` | jq 1.8.2 |
| | `ffprobe` | ffprobe 9.1, headers only |
| Environment: for the sandbox of an agent | `node` | Node.js 26, npm |
| | `python` | Python 3.13, uv |
| | `debug` | bash, curl, dig, git, jq, openssl, psql 18, Python 3.13, ripgrep, valkey-cli |

`node` and `python` also hold bash, curl, git, jq and ripgrep. They have no C compiler: a package
without a prebuilt binary needs an image of your own, with one of these as its base.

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

## Test

`./test.sh` builds every image, then runs it under the limits of a PNeX sandbox. It needs Docker.

CI runs it on amd64 and on arm64.

## Publish

Start the `Publish` workflow on `main`, with a tool and its version. It runs the tests, then pushes
both architectures with their SBOM, and signs the image. A published version never changes.

Check a signature:

```sh
cosign verify docker.io/shanisma/pnex-tool-ffprobe:9.1 \
  --certificate-identity https://github.com/Pnex/pnex-images/.github/workflows/publish.yml@refs/heads/main \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com
```
