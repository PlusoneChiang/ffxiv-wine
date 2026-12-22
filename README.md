# ffxiv-wine

A custom Wine runtime for FINAL FANTASY XIV on macOS. This repository manages pinned upstream sources, patches, builds, code signing, and packaging. The x86_64 runtime runs through Rosetta on Apple Silicon. The ARM64EC runtime uses FEX to run x86-64 game code.

| Target | Components | Deployment target |
| --- | --- | --- |
| x86_64 | WineHQ + Wine patches + DXMT or Mullion | macOS 13.5 |
| ARM64EC | WineHQ + Wine patches + FEX + DXMT or Mullion | Apple Silicon, macOS 27.0 |

## Sources and patches

| Submodule | Version and purpose |
| --- | --- |
| [winehq](https://gitlab.winehq.org/wine/wine) | `wine-12.0-rc3`, the Wine source used for builds. |
| [winecx](https://github.com/marzent/winecx/tree/ff-wine-12) | `ff-wine-12`, the reference for XIV on Mac (XOM) patches. |
| [fex](https://github.com/FEX-Emu/FEX/releases/tag/FEX-2612.1) | `FEX-2612.1`, the FEX source used for ARM64EC builds. |

- **Wine** builds from the official WineHQ source for both architectures. The build applies [XIV on Mac (XOM) patches ported from winecx](patches/wine/xom-wine/), [selected Hadron patches](patches/wine/hadron-wine/), and [this project's fixes (XTC)](patches/wine/xtc-wine/), in that order. Hadron provides Wine-side support for FEX's `MAP_JIT` allocations.
- **FEX** builds from the official FEX source for ARM64EC. The build applies [athei's macOS patches](patches/fex/athei-fex/), [selected Hadron patches](patches/fex/hadron-fex/), and [this project's fixes (XTC)](patches/fex/xtc-fex/), in that order. Hadron's rpmalloc patch applies separately to the nested rpmalloc submodule.
- [DXMT](overrides/dxmt/) and [Mullion](overrides/mullion/) each keep their Direct3D 10 and 11 DLLs together with their native `winemetal.so`. [Shared overrides](overrides/lib/) contain the x86_64 `d3dcompiler_47.dll`. Both bundled graphics backends require macOS 15.0 or later. See the [third-party notices](NOTICE.md#prebuilt-graphics-components) for versions and licenses.

## Build

Both targets require macOS, Xcode tools, and Nix. Set `CSC_NAME` to an available signing identity. ARM64EC also requires CMake, LLVM-MinGW with ARM64EC support, and a provisioning profile matching the signing identity and bundle ID `com.xivthecalamity.winecx.loader` at `~/XTC_Wine_ARM64_Distribution.provisionprofile`. Place LLVM-MinGW in `temp/llvm-mingw/bin`, add its bin directory to `PATH`, or set `LLVM_MINGW_BIN`.

Run the build commands from the repository root. The build scripts initialize the required source submodules and prepare patched sources as needed.

Both build scripts default to `dxmt`. To use Mullion, pass `mullion` as the first argument (for example, `./scripts/build_arm64ec.sh mullion`). The build installs only the selected backend alongside any shared overrides. The release scripts package the backend already installed in the runtime.

### x86_64

```sh
./scripts/build_x86_64.sh
./scripts/package-wine-release.sh v2026.12.11
```

Nix provides the x86_64 Darwin toolchain. The runtime is installed to `wine/x86_64/`.

### ARM64EC

```sh
./scripts/build_arm64ec.sh
./scripts/package-wine-arm64ec-release.sh v2026.12.11
```

The ARM64EC build also prepares the FEX source and initializes its nested submodules when needed. Apple Clang builds the native Wine components. LLVM-MinGW builds the Windows PE components and the FEX ARM64EC DLL. The runtime is installed to `wine/arm64ec/`. athei FEX tries hardware TSO by default. Set `FEX_HARDWARE_TSO=0` when running Wine to use software TSO.

Replace `v2026.12.11` with the release version you want to use. Both targets write `ffxiv-wine-{WINE_VERSION}-{ARCH}-{VERSION}.tar.xz` and its `.sha256` file to `Release/`. `WINE_VERSION` is the built runtime's Wine version without the Git revision suffix, and `ARCH` is `ARM64EC` or `x86_64`.

Both builds cache patched Wine sources under `temp/wine-sources/`. The cache key includes the pinned Wine commit and the contents and order of all Wine patches, so a patch change selects a fresh source tree. ARM64EC also caches FEX under `temp/fex-sources/` using the pinned FEX commit and the ordered athei, Hadron, XTC, and rpmalloc patches. Changing the FEX source path reconfigures both CMake builds. To use a custom source, pass a new output path to `prepare-wine-source.sh` or `prepare-fex-source.sh`, then set `WINE_SOURCE` or `FEX_SOURCE` when building.

The ARM64EC build keeps its Wine and FEX build directories under `temp/` between runs. Switching graphics backends reuses compiled Wine and FEX files and installs and signs the selected runtime.

### ARM64EC diagnostics

Set `FEX_SILENTLOG=0` on the process that launches the ARM64EC runtime. The `FEX ARM64EC` startup line reports UnixLib availability, JIT write protection support, hardware and per-thread TSO, CPU features (LSE, RCPC, FlagM), and the disk cache setting and format. The default FEX configuration keeps logging off.

For a short diagnostic run, launch a Windows x86-64 executable and capture stderr.

```sh
FEX_SILENTLOG=0 WINEDEBUG=+virtual ./wine/arm64ec/bin/wine /path/to/program.exe 2>arm64ec.log
grep -E 'FEX ARM64EC|FEX cache mapping|Loaded cache|Failed to load cache|MAP_JIT|falling back to RWX' arm64ec.log
```

`FEX cache mapping` shows the mapped address and size alongside the requested inclusive bounds. Check `Loaded cache` for successful loading. A cache format number alone only identifies the format. A `mapped … as MAP_JIT` trace confirms a successful Wine mapping. `JITWriteProtect=true` only indicates support. If initial allocation fails, look for `failed to map` and FEX's `falling back to RWX`. Pages converted to ordinary mappings use Wine's W^X handling if they need both write and execute permissions again.

The Wine virtual memory trace is verbose and may contain addresses and file paths. Keep it local and disable it after testing.

### 2026 Steam Controller

Both runtimes use SDL3 through sdl2-compat. To check whether Wine sees the controller, run `./wine/x86_64/bin/wine control joy.cpl` or `./wine/arm64ec/bin/wine control joy.cpl` for your build. If macOS detects the controller but Wine doesn't, check Input Monitoring for the app that launches Wine under System Settings > Privacy & Security.

## Licensing

This project's own work is licensed under the [GNU General Public License, version 3](LICENSE). See the [third-party notices](NOTICE.md) for third-party terms.
