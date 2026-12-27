# XTC Wine patch series

This series is applied after the XOM and Hadron series on WineHQ `wine-12.0-rc3`.
The first three patches preserve the order and authorship of the XTC fixes
from `PlusoneChiang/winecx`. The fourth backports a fix from `athei/wine`.
The fifth restores the local DXMT and Mullion changes previously carried
in Wine 11.23's XOM patch 0013.

| Original commit | Change |
| --- | --- |
| `e94ccd80522` | Correct fullscreen mask coordinates in `winemac`. |
| `f2333df5004` | Fix media buffer sizing and alignment, video sample lengths, and WMV prefetch and pause/resume. |
| `cd2c8cdc74b` | Correct CoreAudio device notifications and default output changes, including missing devices and reference cleanup. |
| [`42a108cc805`](https://github.com/athei/wine/commit/42a108cc8059b193edbc2698fdb998ce97813b22) | Disable AppKit AutoFill for Wine input contexts by default. |
| `2e6c08336bd` | Return native Cocoa Metal views for DXMT and Mullion and retain the client surface for the lifetime of the Metal view. |
| Local XTC 0006 | Set the Wine loader bundle identifier to `com.xivthecalamity.winecx.loader`. |
| Local XTC 0009 (POC 3) | Use Wine’s existing compiler atomics for ARM64EC acquire, release and relaxed accesses in `winnt.h`. Keep the x86 and x86_64 paths unchanged. |
| Local XTC 0010 (RC2 H, RC3 I) | Keep XOM 0017’s 64 spins and XOM 0020’s acquire/release ordering. After 16 yields, back off with non-alertable sleeps from 50 µs to 1 ms. |
| Local XTC 0011 | Raise matching macOS IME candidate panels above the active fullscreen window during composition without lowering the game window. |

Run `./scripts/prepare-wine-source.sh` from the repository root to apply the XOM, Hadron, and XTC
series in order. The resulting source defaults to `temp/wine-src`.
