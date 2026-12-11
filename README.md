# ffxiv-wine

A custom Wine runtime for FINAL FANTASY XIV on macOS. This repository manages pinned upstream sources, patches, builds, code signing, and packaging. The x86_64 runtime runs through Rosetta on Apple Silicon. The ARM64EC runtime uses FEX to run x86-64 game code.

| Target | Components | Deployment target |
| --- | --- | --- |
| x86_64 | WineHQ + Wine patches + DXMT | macOS 13.5 |
| ARM64EC | WineHQ + Wine patches + FEX + DXMT | Apple Silicon, macOS 27.0 |

## Sources and patches

| Submodule | Version and purpose |
| --- | --- |
| [winehq](https://gitlab.winehq.org/wine/wine) | `wine-11.23`, the Wine source used for builds. |
| [winecx](https://github.com/marzent/winecx/tree/ff-wine-11.17) | `ff-wine-11.17`, the reference for XIV on Mac (XOM) patches. |
| [fex](https://github.com/FEX-Emu/FEX/releases/tag/FEX-2612.1) | `FEX-2612.1`, the FEX source used for ARM64EC builds. |

- The [Wine patches](patches/wine/) are applied in XOM, XTC, then Hadron order. Hadron provides the Wine-side support for FEX's `MAP_JIT`.
- The [FEX patches](patches/fex/) are applied in athei, selected Hadron, then XTC order. Hadron's rpmalloc patch applies to the nested rpmalloc submodule.
- The [overrides directory](overrides/) contains [DXMT 0.81](https://github.com/3Shain/dxmt/releases/tag/v0.81) and other graphics components used during packaging. The DXMT libraries require macOS 15.0 or later. See the [third-party notices](NOTICE.md#prebuilt-graphics-components) for their sources and terms.

## Build

Both targets require macOS, Xcode tools, and Nix. Set `CSC_NAME` to an available signing identity. ARM64EC also requires CMake, LLVM-MinGW with ARM64EC support, and a provisioning profile that matches the signing identity at `~/XTC_Wine_ARM64_Distribution.provisionprofile`. Place LLVM-MinGW in `temp/llvm-mingw/bin`, add its bin directory to `PATH`, or set `LLVM_MINGW_BIN`.

Run the build commands from the repository root. The build scripts initialize the required source submodules and prepare patched sources as needed.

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

Both builds cache patched Wine sources under `temp/wine-sources/`. The cache key includes the pinned Wine commit and the contents and order of all Wine patches, so a patch change selects a fresh source tree. ARM64EC prepares `temp/fex-src` when that directory is missing. To use a custom source, pass a new output path to `prepare-wine-source.sh` or `prepare-fex-source.sh`, then set `WINE_SOURCE` or `FEX_SOURCE` when building.

### 2026 Steam Controller

Both runtimes use SDL3 through sdl2-compat. To check whether Wine sees the controller, run `./wine/x86_64/bin/wine control joy.cpl` or `./wine/arm64ec/bin/wine control joy.cpl` for your build. If macOS detects the controller but Wine doesn't, check Input Monitoring for the app that launches Wine under System Settings > Privacy & Security.

## Licensing

This project's own work is licensed under the [GNU General Public License, version 3](LICENSE). See the [third-party notices](NOTICE.md) for third-party terms.
