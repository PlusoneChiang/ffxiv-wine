# athei macOS FEX patch series

The build applies this full series first, followed by selected Hadron patches and the XTC patch.

- Official build base: FEX-2612.1 at `89de358992ff7d14a789010f320d067866d9697d`.
- Source: [athei/FEX macos-patched](https://github.com/athei/FEX/tree/macos-patched)
  at `7cfbcc683c86a9f239e076437afb44e89a1e3903`.
- Common ancestor: FEX-2612 at `76adaa0f69d5534cd4d6978983d3a165ae39242c`.

The 62 commits cover macOS Wine integration, per-thread hardware TSO,
JIT memory and cache handling, Windows exception and memory handling, and
x87 and WOW64 fixes. The port keeps the FEX-2612.1 disk-cache fork hooks
alongside athei's pause and resume hooks.
