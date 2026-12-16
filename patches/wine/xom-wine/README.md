# XOM Wine patch series

- Source: [marzent/winecx](https://github.com/marzent/winecx/tree/84808b4fcc2dc0c69b777fb74881bbf6889ebef3) `ff-wine-12` at `84808b4fcc2dc0c69b777fb74881bbf6889ebef3`.
- Base and build target: WineHQ `wine-12.0-rc2` at `a2dbe4e6354dfa797077a08d9674ddd274530a98`.

The series includes all 49 commits in upstream order. MSync raises the
server protocol version from 993 to 994. The macOS bundle and global menu
both use the name `FINAL FANTASY XIV` for all game regions.

Run `./scripts/prepare-wine-source.sh --for-build` from the repository root
to prepare the cached Wine source used by both architectures. To verify
the series in a fresh directory, pass a new output path instead.
The script applies XOM, XTC, then Hadron. XTC retains the fullscreen mask
coordinate conversion before XOM applies the content scale.
