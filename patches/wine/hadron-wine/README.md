# Hadron Wine patches

These patches come from [Broyojo/hadron](https://github.com/Broyojo/hadron/tree/09d4f4e57aa14ebaba6284a9614024ffe4c54b4d/patches/wine)
at `09d4f4e57aa14ebaba6284a9614024ffe4c54b4d`, based on WineHQ 11.23.
They apply after XOM and XTC on WineHQ 12.0-rc2.

| Local | Hadron | Change |
| --- | --- | --- |
| 0001 | 0006 | Apply opt-in hardware TSO to Wine threads and restore it after signal handling. |
| 0002 | 0007 | Support the Wine allocation flag that FEX uses for MAP_JIT-backed buffers. |
| 0003 | 0015 | Report ARM64 CPU ID registers using macOS feature information. |
| 0004 | 0019 | Skip occupied macOS mappings when searching for free address space. |
| 0005 | 0033 | Bound ARM64EC bitmap lookups in `RtlIsEcCode` to the 47-bit user address space. |
| 0006 | 0044 | Respect the lower address limit in top-down allocations. |
| 0007 | 0047 | Stop ARM64 and ARM64EC exception dispatch when unwinding returns to the same frame. |

The active athei FEX series controls hardware TSO through `FEX_HARDWARE_TSO`.

The ARM64EC build and package scripts sign the Wine loader with the
cross-architecture and allow-jit entitlements.
