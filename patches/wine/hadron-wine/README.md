# Hadron Wine patches for FEX

These patches port Hadron Wine patches 0006 and 0007 from
[Broyojo/hadron](https://github.com/Broyojo/hadron) at
`09d4f4e57aa14ebaba6284a9614024ffe4c54b4d`. They are applied after the
XOM and XTC queues on WineHQ 11.23.

- Apply the opt-in hardware TSO mode to Wine threads and restore it after signal handling.
- Support the Wine allocation flag that FEX uses for MAP_JIT-backed buffers.

The active athei FEX series controls hardware TSO through `FEX_HARDWARE_TSO`.

The ARM64EC build and package scripts sign the Wine loader with the
cross-architecture and allow-jit entitlements.
