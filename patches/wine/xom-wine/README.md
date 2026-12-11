# XOM Wine patch series

- XOM source: `marzent/winecx` `ff-wine-11.17` at `58d4407e1b9c7248ce52f87e8ad5550f441836fb`.
- XOM base: WineHQ `wine-11.17` at `36b6a2cf679`.
- Target base: WineHQ `wine-11.23` at `6a4bd25bb98dd0a840bef4a5ee8e8f4e07f3a987`.
- Previous port used as the starting point: `PlusoneChiang/winecx` through `be9f4f29d13`, immediately before the three XTC fixes.

The 28 numbered patches retain the previous port order. The MSync patch
increments the WineHQ 11.23 server protocol version from 988 to 989.
The XOM source range contains 29 commits. The port omits `6494a556d58`
(`win32u: Avoid setting drawable current if not necessary.`).

Run `./scripts/prepare-wine-source.sh` to apply this series followed by the XTC and Hadron series to the WineHQ
submodule revision in the index. The default output is `temp/wine-src`, used
by both build entry points. Pass a new output path to verify a series without
replacing an existing source tree. XTC patches are maintained separately.
