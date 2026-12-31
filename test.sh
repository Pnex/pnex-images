#!/usr/bin/env bash
# Builds every image, then runs it under the limits of a PNeX sandbox: no root, read-only
# root filesystem, no capability. Usage: ./test.sh
set -euo pipefail
cd "$(dirname "$0")"

limits=(--rm --user 65532:65532 --read-only --cap-drop ALL --security-opt no-new-privileges
  --tmpfs /tmp:exec,mode=1777 --tmpfs /workspace:exec,uid=65532,gid=65532)
box() { docker run "${limits[@]}" "$@"; }
fail() { echo "FAIL: $*" >&2; exit 1; }

for dir in tools/* environments/* stations/*; do
  docker build -q -t "pnex-images/$(basename "$dir"):dev" "$dir" > /dev/null
done

echo "tools: static, on both architectures, and nothing else inside"
for dir in tools/*; do
  name=$(basename "$dir")
  for arch in amd64 arm64; do
    docker build -q --platform "linux/$arch" -t "pnex-images/$name:dev-$arch" "$dir" > /dev/null
    id=$(docker create --platform "linux/$arch" "pnex-images/$name:dev-$arch")
    docker cp -q "$id:/$name" - | tar -xO > "/tmp/pnex-images-$$"
    programs=$(docker export "$id" | tar -tv | awk '$1 ~ /^-..x/ && $3 > 0 { print $NF }')
    docker rm "$id" > /dev/null
    info=$(file -b "/tmp/pnex-images-$$")
    sum=$(sha256sum "/tmp/pnex-images-$$" | cut -d' ' -f1)
    rm "/tmp/pnex-images-$$"
    [[ $info == *static* ]] || fail "$name $arch is not static: $info"
    case "$arch:$info" in amd64:*x86-64* | arm64:*aarch64*) ;; *) fail "$name $arch: $info" ;; esac
    [ "$programs" = "$name" ] || fail "$name $arch holds other programs: $programs"
    # A program built here changes a little with the machine that builds: the published one is amd64.
    [ "$(uname -m)" != x86_64 ] || grep -q "$sum" "$dir/README.md" || fail "$dir/README.md lacks the digest of $arch: $sum"
  done
done

echo "jq reads a value"
[ "$(echo '{"a":[1,2]}' | box -i pnex-images/jq:dev '.a[1]')" = 2 ] || fail jq

echo "ffprobe knows no local file and no other protocol"
[ "$(box pnex-images/ffprobe:dev -v quiet -protocols | xargs)" = "Supported file protocols: Input: http tcp Output: http tcp" ] || fail "ffprobe protocols"

echo "each other tool starts"
for command in "crane version" "grpcurl -version" "helm version" "kubectl version --client" "restic version" "yq --version"; do
  read -r name args <<< "$command"
  # shellcheck disable=SC2086 # the arguments are words
  box "pnex-images/$name:dev" $args > /dev/null 2>&1 || fail "$command"
done

echo "rclone reads an encrypted backup, without a configuration file"
store=$(docker volume create)
trap 'docker volume rm "$store" > /dev/null' EXIT
pass=$(box pnex-images/rclone:dev obscure a-test-password 2> /dev/null)
crypt=(-e RCLONE_CONFIG_BACKUP_TYPE=crypt -e RCLONE_CONFIG_BACKUP_REMOTE=/store/daily
  -e "RCLONE_CONFIG_BACKUP_PASSWORD=$pass")
docker run --rm -v "$store:/store" --user 0 --entrypoint /bin/sh pnex-images/debug:dev -c 'chown 65532:65532 /store'
echo content | box -i -v "$store:/store" "${crypt[@]}" pnex-images/rclone:dev rcat backup:dump.sql 2> /dev/null
box -v "$store:/store:ro" "${crypt[@]}" pnex-images/rclone:dev lsjson backup: 2> /dev/null |
  box -i pnex-images/jq:dev -e 'length == 1 and .[0].Path == "dump.sql" and .[0].Size == 8' > /dev/null || fail "rclone lsjson"
[ "$(box -v "$store:/store:ro" "${crypt[@]}" pnex-images/rclone:dev cat backup:dump.sql 2> /dev/null)" = content ] || fail "rclone cat"
docker run --rm -v "$store:/store:ro" --entrypoint /bin/sh pnex-images/debug:dev -c '! grep -rq content /store && ! ls /store/daily | grep -q dump' || fail "the store is not encrypted"

echo "node: install and test a project"
box -v "$PWD/tests/node:/src:ro" pnex-images/node:dev bash -ec 'cp /src/* . && npm install --silent && npm ci --silent && npm test' > /dev/null || fail node

echo "python: install and test a project"
box -v "$PWD/tests/python:/src:ro" pnex-images/python:dev bash -ec 'cp /src/* . && uv venv -q && uv pip install -q -r requirements.txt && .venv/bin/pytest -q' > /dev/null || fail python

echo "debug: every tool of its README is there"
grep '^| ' environments/debug/README.md | grep -o '`[^`]*`' | tr -d '`' | sort -u |
  box -i pnex-images/debug:dev bash -c 'while read -r tool; do command -v "$tool" > /dev/null || { echo "absent: $tool"; exit 1; }; done
  aria2c --version > /dev/null && python3 -c "import json, sqlite3, ssl"' || fail debug

echo "station firefox: Firefox runs and the screen answers on the VNC socket"
screen=$(docker volume create)
docker run --rm -v "$screen:/tmp" --user 0 --entrypoint /bin/sh pnex-images/debug:dev -c 'chmod 1777 /tmp'
station=$(docker run -d --user 65532:65532 --read-only --cap-drop ALL --security-opt no-new-privileges \
  --shm-size 512m -v "$screen:/tmp" --tmpfs /profile:uid=65532,gid=65532 pnex-images/firefox:dev)
sleep 20
running=$(docker exec "$station" ps -o comm=)
banner=$(docker run --rm -v "$screen:/tmp" --user 65532:65532 pnex-images/python:dev python3 -c \
  'import socket; s = socket.socket(socket.AF_UNIX); s.connect("/tmp/vnc.sock"); print(s.recv(12).decode().strip())')
docker rm -f "$station" > /dev/null
docker volume rm "$screen" > /dev/null
for program in Xvfb openbox x11vnc firefox-bin; do grep -qx "$program" <<< "$running" || fail "station: $program is not running"; done
[ "$banner" = "RFB 003.008" ] || fail "station: VNC answers $banner"

echo "all images pass"
