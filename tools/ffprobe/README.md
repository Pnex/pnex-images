# ffprobe 9.1

Tells the container, codec, dimensions and duration of one media file. Licence: LGPL 2.1 or later.
Source: <https://ffmpeg.org/releases/ffmpeg-9.1.tar.xz>.

Built from the source with little in it: it reads headers over plain HTTP, without decoder, TLS or
playlist. The outpost of PNeX hands it one file at a time (`s3.probe`). The dimensions of a picture
need a decoder, so they are absent.

| Architecture | SHA-256 of `/ffprobe` |
|---|---|
| amd64 | `c7d4f7b882690b8e5f2eb129eb12e3374a35787690c2d1a95b0db262ec45af1f` |
| arm64 | `944cf4f591237739ac41ab616a7de0e03964e2798ae923fea88971292a3d0b41` |
