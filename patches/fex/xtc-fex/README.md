# XTC FEX patch series

Applied after the athei and Hadron queues on FEX-2612.1.

## 0001 · STOS and MOVS

- Source: [PlusoneChiang/FEX](https://github.com/PlusoneChiang/FEX/commit/01e356142e9684cbd19862778e62490db193ae82).
- Honor 32-bit address overrides for STOS and MOVS in 64-bit mode,
  including REP counts and index wraparound. Keep the original MOVS regression test.
- Bump the FEX disk-cache format from 60 to 61 so code generated before
  the fix is rebuilt.

## 0002 · ARM64EC diagnostics

This local patch uses FEX logging (`FEX_SILENTLOG=0`) to report detected features
at startup and address limits when mapping an image cache. It leaves code
generation and the disk-cache format unchanged.
