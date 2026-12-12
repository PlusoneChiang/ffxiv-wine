# Licensing and third-party notices

## Source code and patches

| Component | License and source |
| --- | --- |
| WineHQ and WineCX | GNU LGPL-2.1-or-later. The Wine authors' copyright notices and file-level terms apply. See the [WineHQ license](winehq/LICENSE), [WineCX license](winecx/LICENSE), and [LGPL text](LICENSES/LGPL-2.1.txt). |
| XOM Wine patches | Wine changes from [marzent/winecx](https://github.com/marzent/winecx) retain the original LGPL-2.1-or-later and file-level notices. The patches retain commit authorship and source records. |
| Hadron Wine patches | Copyright © 2026 David Andrews. LGPL-2.1-or-later. See the [Hadron Wine patch license](patches/wine/hadron-wine/LICENSE). |
| FEX and athei FEX patches | The FEX code from [FEX-Emu/FEX](https://github.com/FEX-Emu/FEX) and [athei/FEX](https://github.com/athei/FEX) is MIT-licensed. Individual files and dependencies retain their original notices. See the [FEX MIT license](LICENSES/FEX-MIT.txt). |
| Hadron FEX patches | Copyright © 2026 David Andrews. MIT. See the [Hadron FEX patch license](patches/fex/hadron-fex/LICENSE). The nested rpmalloc source is covered by its [upstream terms](https://github.com/FEX-Emu/rpmalloc/tree/ed227446afce6ff505b312bae1e10a3daaeeea39). |

## Prebuilt graphics components

- The modules in `overrides/dxmt/`, including `nvapi64.dll` and `nvngx.dll`, come from the [DXMT 0.81 release](https://github.com/3Shain/dxmt/releases/tag/v0.81), built from [commit `ca4f7fb`](https://github.com/3Shain/dxmt/tree/ca4f7fb1865e8b5bf4e09026ed1763898b2e6709). The release archive `dxmt-v0.81.tar.gz` has SHA-256 `476e59eccd974c3dc74510ea8a9d8d923684414ff1a67c3c76d919cc05eccbe3`. See the [DXMT license notice](LICENSES/DXMT-LICENSE.txt) and the [LGPL text](LICENSES/LGPL-2.1.txt).
- The Direct3D 10 and 11 overrides in `overrides/mullion/`, including `nvapi64.dll` and `nvngx.dll`, come from the [Mullion CI build](https://github.com/dttdrv/mullion/actions/runs/48769258877) of [commit `9fa542e`](https://github.com/dttdrv/mullion/tree/9fa542e7f834eba0d1a9f9fa72c0a82cfc7e6deb). See the [LGPL text](LICENSES/LGPL-2.1.txt), the upstream [DXMT LGPL notice](LICENSES/DXMT-LICENSE.txt) and [DXMT MIT notice](LICENSES/DXMT-MIT.txt), and the [LLVM license and notices](LICENSES/Mullion-LLVM.txt) included with the Mullion artifact.
- The shared `overrides/lib/x86_64-windows/d3dcompiler_47.dll` contains Microsoft identification strings. Its original distribution package and applicable redistribution terms have yet to be confirmed.

## Runtime dependencies

Libraries packaged through Nix retain their upstream licenses. Playback uses GStreamer, its plug-ins, and FFmpeg. Fonts and TLS use FreeType and GnuTLS, and the x86_64 runtime also includes MoltenVK. FFmpeg's terms depend on the build options used. FEX's native and statically linked dependencies also retain their own notices. [GStreamer licensing](https://gstreamer.freedesktop.org/documentation/frequently-asked-questions/licensing.html) · [FFmpeg licensing](https://www.ffmpeg.org/legal.html) · [MoltenVK license](https://github.com/KhronosGroup/MoltenVK/blob/main/LICENSE)

Both runtimes use sdl2-compat and SDL3 for controller input. Their zlib license notices are included under `share/licenses/`. [sdl2-compat license](https://github.com/libsdl-org/sdl2-compat/blob/release-2.32.74/LICENSE.txt) · [SDL3 license](https://github.com/libsdl-org/SDL/blob/release-3.4.22/LICENSE.txt)

For each runtime release, verify the included dependencies, include their applicable license and copyright notices, provide corresponding source as required by their terms, and confirm the provenance and redistribution rights of prebuilt graphics binaries.

## Trademarks

FINAL FANTASY and FINAL FANTASY XIV are trademarks or registered trademarks of Square Enix Holdings Co., Ltd. Square Enix does not sponsor or endorse this project.
