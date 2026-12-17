# rclone 1.76.1

Reads and lists remote storage, encrypted (`crypt`) or not. Licence: MIT.

| Architecture | SHA-256 of `/rclone` |
|---|---|
| amd64 | `61cf690cecc327eb3d9cfa0fcb2555f1a068c580ab59ae2bbd87f15ddd9c2192` |
| arm64 | `80f1eda994a7488173c699743d6cfdb03b163ebd7ca39bb782cf0bd2bec889c0` |

Remotes come from `RCLONE_CONFIG_<REMOTE>_<OPTION>` variables: no configuration file is needed.

**Danger:** rclone can also write and delete. Give it a storage key that only reads.
A password from `rclone obscure` is hidden, not encrypted: treat it as plain text.
