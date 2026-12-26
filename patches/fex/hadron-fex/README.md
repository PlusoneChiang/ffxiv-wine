# Hadron FEX patches

Seven patches from [Broyojo/hadron](https://github.com/Broyojo/hadron) at
`09d4f4e57aa14ebaba6284a9614024ffe4c54b4d` are applied after the athei series
on FEX-2612.1.

| Original Hadron patches | Retained changes |
| --- | --- |
| 0002–0003 | 64 KiB guard regions for the call/return stack and JIT buffers. |
| 0006–0007 | SERIALIZE decoding and the LLVM-MinGW `preserve_all` workaround. |
| 0009–0011 | Block-link revalidation, lookup-cache teardown ordering, and jump-to-zero handling. |

The athei series supplies macOS UnixLib, hardware TSO, MAP_JIT, and
writable-code validation. The SERIALIZE port raises the disk-cache format
from 59 to 60, before the XTC patch raises it to 61. The rpmalloc patch
is still applied to the nested checkout at
`ed227446afce6ff505b312bae1e10a3daaeeea39`.

ARM64EC builds prepare FEX automatically in `temp/fex-sources/`, keyed by
the pinned FEX commit and the ordered athei, Hadron, XTC, and rpmalloc patches.
Run `./scripts/prepare-fex-source.sh` to prepare a separate tree in
`temp/fex-src`, or pass a new output path. Set `FEX_SOURCE` to build from
a custom prepared tree.
