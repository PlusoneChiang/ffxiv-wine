# XTC Wine patch series

These three patches are applied after the XOM series on WineHQ `wine-11.23`.
They preserve the order and authorship of the XTC fixes from
`PlusoneChiang/winecx`:

| Original commit | Change |
| --- | --- |
| `e94ccd80522` | Correct fullscreen mask coordinates in `winemac`. |
| `f2333df5004` | Fix media buffer sizing and alignment, video sample lengths, and WMV prefetch and pause/resume. |
| `cd2c8cdc74b` | Correct CoreAudio device notifications and default output changes, including missing devices and reference cleanup. |

Run `./scripts/prepare-wine-source.sh` from the repository root to apply the XOM, XTC, and Hadron
series in order. The resulting source defaults to `temp/wine-src`.
