# Evaluation of the tools written in Blood

[Blood](https://github.com/anomalyco/blood) is a young systems language whose authors rewrite common
tools for speed. This journal keeps what was measured, so that the next look starts from here.

## 2026-12-31: nothing adopted

**Decision:** no image changes. An outpost sends a request from time to time: the speed of `jq` is
not a limit today.

Measured on one amd64 machine with 16 threads, in containers without network.

### `bjq`, for `jq`: the only candidate

Blood 0.0.28, `jq` 1.8.2. Input: 300,000 lines of NDJSON, 39 MB. Both gave the same output.

| Filter | `jq` | `bjq` | Gain |
|---|---|---|---|
| `select(.status>=400)\|{id,path,ms}` | 588 ms | 76 ms | 8× |
| `with_entries(.key\|=ascii_upcase)` | 7.31 s | 0.67 s | 11× |
| `-s 'group_by(.status)'` (published `bjq` 0.1.2) | 1.37 s | 0.16 s | 9× |
| `.a[1]` on a file of 12 bytes (published `bjq` 0.1.2) | 1.04 ms | 0.56 ms | 2× |

- **Size:** 4.1 MB for the static amd64 program, against 2.3 MB for `jq`.
- **Published programs:** they need glibc, so they do not run in `FROM scratch`.
- **Static build:** it works from the source, in about 35 s for each architecture. The amd64 one runs
  in `FROM scratch` under most limits of the sandbox. The arm64 one builds, but was never run.
- **Differences:** its README lists some error messages and numerical results that differ from `jq`.

To build it, with clang, lld and `musl-dev`, in the source of Blood:

```sh
BLOOD_CPU=generic blood build apps/bjq/main.blood --release --target x86_64-unknown-linux-musl -o bjq
```

For `aarch64-unknown-linux-musl`, set `BLOOD_MUSL_SYSROOT` to the `usr` folder of an Alpine arm64 root
with `musl-dev` and `gcc`, and `BLOOD_CC` to a wrapper named `clang` that adds `--sysroot`, and `-B`
and `-L` with the GCC folder of that root.

### `bgrep`, for `ripgrep`: too little gain

`bgrep` 0.1.9 took 16 ms and `ripgrep` 14.1.1 took 21 ms on the source of Blood, with the same lines
found. The Wolfi package stays.

### `smear-probe`, for `ffprobe`: does not fit

[smear](https://github.com/alecharmon/smear) 0.1.0, published the day before, against our `ffprobe`
9.1, on 20 valid files and without FFmpeg next to it.

| | Our `ffprobe` | `smear-probe` |
|---|---|---|
| Files read over HTTP, as `s3.probe` serves them | 20 | 0 |
| Local files read | not built for it | 8 |
| Size of the amd64 program | 2.0 MB | 13.4 MB |
| Published program | static | needs glibc |
| Linux arm64 | yes | not published |

- **Read, local only:** H.264 in MP4, MOV and MKV; M4A, MP3, WAV, FLAC.
- **Refused:** HEVC, VP9 in WebM, fragmented MP4, AVI, TS, FLV, raw AAC, Ogg, PNG, JPEG, GIF, WebP.
- It hands what it cannot do to an installed FFmpeg: the image would hold both.

### Not tested

- The conformance suite of `bjq`, its memory use, and a signature on the releases.
- `bfd`, `bdu`, `bawk` and the other tools of Blood.
- `smear` with the exact options of the outpost, as a static program, or in place of `ffmpeg`.

## When to look again

- **`bjq`:** an outpost has to filter large JSON files, or Blood reaches 1.0. It calls itself early
  pre-alpha today, without compatibility between versions.
- **`smear-probe`:** it reads HTTP without FFmpeg, knows HEVC, WebM and TS, and has an arm64 program.
