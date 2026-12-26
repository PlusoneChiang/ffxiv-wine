# XOM Wine patch series

- Source: [marzent/winecx](https://github.com/marzent/winecx/tree/84808b4fcc2dc0c69b777fb74881bbf6889ebef3) `ff-wine-12` at `84808b4fcc2dc0c69b777fb74881bbf6889ebef3`.
- Base and build target: WineHQ `wine-12.0-rc3` at `c8cb72863a2413b76c292ed9f2bd79cfcd1ecb32`.

The series keeps the original numbering of 47 commits. WineHQ rc3 already
includes the IME fix (0016) and both Mach port fixes (0049). MSync raises the
server protocol version from 993 to 994. The macOS bundle and global menu
both use the name `FINAL FANTASY XIV` for all game regions.

Run `./scripts/prepare-wine-source.sh --for-build` from the repository root
to prepare the cached Wine source used by both architectures. To verify
the series in a fresh directory, pass a new output path instead.
The script applies XOM, Hadron, then XTC. XTC retains the fullscreen mask
coordinate conversion before XOM applies the content scale.
