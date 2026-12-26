# Hadron Wine patches

These patches come from [Broyojo/hadron](https://github.com/Broyojo/hadron/tree/09d4f4e57aa14ebaba6284a9614024ffe4c54b4d/patches/wine)
at `09d4f4e57aa14ebaba6284a9614024ffe4c54b4d`, based on WineHQ 11.23.
They apply after XOM and before XTC on WineHQ 12.0-rc3.

| Local | Hadron | Change |
| --- | --- | --- |
| 0002 | 0007 | Support the Wine allocation flag that FEX uses for MAP_JIT-backed buffers. |
| 0003 | 0015 | Report ARM64 CPU ID registers using macOS feature information. |
| 0004 | 0019 | Skip occupied macOS mappings when searching for free address space. |
| 0005 | 0033 | Bound ARM64EC bitmap lookups in `RtlIsEcCode` to the 47-bit user address space. |
| 0006 | 0044 | Respect the lower address limit in top-down allocations. |
| 0007 | 0047 | Stop ARM64 and ARM64EC exception dispatch when unwinding returns to the same frame. |

Local patch 0001 was removed. FEX alone controls per-thread hardware TSO.
It tries hardware TSO by default. Set `FEX_HARDWARE_TSO=0` to use software TSO.

The ARM64EC build and package scripts sign the Wine loader with the
cross-architecture and allow-jit entitlements.
