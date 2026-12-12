#!/bin/bash
# Build and sign the Apple Silicon Wine runtime with FEX.
# Usage: ./scripts/build_arm64ec.sh [dxmt|mullion]
# Use LLVM_MINGW_BIN, the local temp/llvm-mingw/bin directory, or PATH.
# Set WINE_SOURCE and FEX_SOURCE to prepared source trees when using custom paths.
# Use the Wine distribution profile in the home directory and sign with CSC_NAME.

set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEFAULT_BUILD_DIR="$PROJECT_ROOT/temp/wine-arm64ec"
BUILD_DIR="${WINE_ARM64EC_BUILD_DIR:-$DEFAULT_BUILD_DIR}"
FEX_SOURCE="${FEX_SOURCE:-$PROJECT_ROOT/temp/fex-src}"
FEX_BUILD_DIR="$PROJECT_ROOT/temp/fex"
INSTALL_DIR="$PROJECT_ROOT/wine/arm64ec"
ENTITLEMENTS_PATH="$PROJECT_ROOT/scripts/entitlements.wine-arm64.plist"
DEPENDENCIES="$PROJECT_ROOT/temp/wine-arm64ec-dependencies"
CROSS_FLAGS="-O2 -g0"
# Match PE file offsets to the macOS page size while keeping Wine's section alignment.
CROSS_LINK_FLAGS="-s -Wl,--file-alignment,$(getconf PAGESIZE)"
PROFILE_SOURCE="$HOME/XTC_Wine_ARM64_Distribution.provisionprofile"
WINE_BUNDLE_ID="com.xivthecalamity.winecx.loader"

if [ "$#" -gt 1 ]; then
    printf 'Usage: %s [dxmt|mullion]\n' "$0" >&2
    exit 1
fi
source "$PROJECT_ROOT/scripts/graphics-overrides.sh"
select_graphics_overrides "$PROJECT_ROOT" aarch64 "$@"

if [ "$(uname -s)" != Darwin ] || [ "$(uname -m)" != arm64 ]; then
    echo "Run this script from a native arm64 shell on Apple Silicon macOS." >&2
    exit 1
fi
mkdir -p "$PROJECT_ROOT/temp"
BUILD_LOCK="$PROJECT_ROOT/temp/.arm64ec-build.lock"
if ! /usr/bin/shlock -f "$BUILD_LOCK" -p "$$"; then
    echo 'Another ARM64EC build is already running.' >&2
    exit 1
fi
trap 'rm -f "$BUILD_LOCK"' EXIT

if [ -z "${WINE_SOURCE:-}" ]; then
    WINE_SOURCE="$("$PROJECT_ROOT/scripts/prepare-wine-source.sh" --for-build)"
fi
if [ ! -x "$WINE_SOURCE/configure" ]; then
    echo "Wine configure is missing at $WINE_SOURCE/configure. Set WINE_SOURCE to a prepared source tree." >&2
    exit 1
fi
WINE_SOURCE="$(cd "$WINE_SOURCE" && pwd)"
if [ "$FEX_SOURCE" = "$PROJECT_ROOT/temp/fex-src" ] &&
    [ ! -e "$FEX_SOURCE" ] && [ ! -L "$FEX_SOURCE" ]; then
    "$PROJECT_ROOT/scripts/prepare-fex-source.sh"
fi
if [ ! -f "$FEX_SOURCE/CMakeLists.txt" ] ||
    [ ! -f "$FEX_SOURCE/Source/Windows/UnixLib/CMakeLists.txt" ] ||
    [ ! -f "$FEX_SOURCE/External/fmt/CMakeLists.txt" ]; then
    echo "Prepare the patched FEX source and initialize its dependencies, or set FEX_SOURCE." >&2
    exit 1
fi
FEX_SOURCE="$(cd "$FEX_SOURCE" && pwd)"
if [ ! -f "$PROFILE_SOURCE" ]; then
    echo "Wine distribution provisioning profile not found at $PROFILE_SOURCE" >&2
    exit 1
fi
if [ -z "${CSC_NAME:-}" ] || [ "$CSC_NAME" = - ]; then
    echo "Set CSC_NAME to the signing identity for the distribution provisioning profile." >&2
    exit 1
fi

if [ -z "${LLVM_MINGW_BIN:-}" ] && [ -d "$PROJECT_ROOT/temp/llvm-mingw/bin" ]; then
    LLVM_MINGW_BIN="$PROJECT_ROOT/temp/llvm-mingw/bin"
fi
if [ -n "${LLVM_MINGW_BIN:-}" ]; then
    LLVM_MINGW_BIN="$(cd "$LLVM_MINGW_BIN" && pwd)"
    export PATH="$LLVM_MINGW_BIN:$PATH"
fi
if ! command -v cmake >/dev/null; then
    echo "CMake is required to build FEX." >&2
    exit 1
fi
for tool in aarch64-w64-mingw32-clang arm64ec-w64-mingw32-clang arm64ec-w64-mingw32-clang++ \
    x86_64-w64-mingw32-clang llvm-readobj llvm-strip; do
    if ! command -v "$tool" >/dev/null; then
        echo "${tool} not found. Add LLVM-MinGW to PATH or set LLVM_MINGW_BIN to its bin directory." >&2
        exit 1
    fi
done
validate_graphics_overrides

# Use Homebrew Bison when the system version is too old for Wine.
if [ "$(command -v bison)" = /usr/bin/bison ] && [ -x /opt/homebrew/opt/bison/bin/bison ]; then
    export PATH="/opt/homebrew/opt/bison/bin:$PATH"
fi

NIX_BUILD="$(command -v nix-build || true)"
NIX_BUILD="${NIX_BUILD:-/nix/var/nix/profiles/default/bin/nix-build}"
if [ ! -x "$NIX_BUILD" ]; then
    echo "Nix is required to build the Apple Silicon runtime dependencies." >&2
    exit 1
fi
"$NIX_BUILD" "$PROJECT_ROOT/scripts/arm64ec-dependencies.nix" --out-link "$DEPENDENCIES"
DEPENDENCIES="$(cd "$DEPENDENCIES" && pwd -P)"
source "$DEPENDENCIES/configure.env"

SDKROOT="$(xcrun --sdk macosx --show-sdk-path)"
export SDKROOT
export MACOSX_DEPLOYMENT_TARGET=27.0
export CODESIGN_IDENTITY="$CSC_NAME"
# Use a relative profile path in the generated Wine Makefile.
export PROVISIONING_PROFILE=wine-arm64.provisionprofile
mkdir -p "$BUILD_DIR"
cd "$BUILD_DIR"
BUILD_DIR="$PWD"
if ! cmp -s "$PROFILE_SOURCE" "$PROVISIONING_PROFILE"; then
    cp "$PROFILE_SOURCE" "$PROVISIONING_PROFILE"
fi

JOBS="${JOBS:-$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 4)}"
TOOLCHAIN_FINGERPRINT="$(
    {
        printf '%s\n' "$SDKROOT" "$MACOSX_DEPLOYMENT_TARGET"
        shasum -a 256 "$SDKROOT/SDKSettings.plist" || exit
        /usr/bin/clang --version || exit
        for compiler in aarch64-w64-mingw32-clang arm64ec-w64-mingw32-clang \
            arm64ec-w64-mingw32-clang++ x86_64-w64-mingw32-clang; do
            command -v "$compiler" || exit
            "$compiler" --version || exit
        done
    } | shasum -a 256 | awk '{print $1}'
)"

FEX_PE_FLAGS=(
    -DCMAKE_TOOLCHAIN_FILE="$FEX_SOURCE/Data/CMake/toolchain_mingw.cmake"
    -DMINGW_TRIPLE=arm64ec-w64-mingw32 -DCMAKE_BUILD_TYPE=Release
    -DENABLE_LTO=OFF -DBUILD_TESTING=OFF -DENABLE_FEXCORE_PROFILER=ON
    -DTUNE_CPU=none -DRANGES_NATIVE=OFF
)
FEX_UNIX_FLAGS=(
    -DCMAKE_CXX_COMPILER=/usr/bin/clang++ -DCMAKE_CXX_STANDARD=17
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_OSX_ARCHITECTURES=arm64
    -DCMAKE_OSX_DEPLOYMENT_TARGET="$MACOSX_DEPLOYMENT_TARGET"
)
FEX_FINGERPRINT="$(
    {
        printf '%s\n' "$TOOLCHAIN_FINGERPRINT" "$FEX_SOURCE" "${CMAKE_GENERATOR:-}" \
            "${CFLAGS:-}" "${CXXFLAGS:-}" "${LDFLAGS:-}" \
            "${FEX_PE_FLAGS[@]}" "${FEX_UNIX_FLAGS[@]}"
        shasum -a 256 "$FEX_SOURCE/Data/CMake/toolchain_mingw.cmake" || exit
        cmake --version
    } | shasum -a 256 | awk '{print $1}'
)"
FEX_CONFIGURED="$FEX_BUILD_DIR/.configured"
if [ ! -f "$FEX_BUILD_DIR/arm64ec/CMakeCache.txt" ] || [ ! -f "$FEX_BUILD_DIR/unix/CMakeCache.txt" ] ||
    [ ! -f "$FEX_CONFIGURED" ] || [ "$(cat "$FEX_CONFIGURED")" != "$FEX_FINGERPRINT" ]; then
    rm -f "$FEX_CONFIGURED"
    rm -rf "$FEX_BUILD_DIR/arm64ec" "$FEX_BUILD_DIR/unix"
    cmake -S "$FEX_SOURCE" -B "$FEX_BUILD_DIR/arm64ec" "${FEX_PE_FLAGS[@]}"
    cmake -S "$FEX_SOURCE/Source/Windows/UnixLib" -B "$FEX_BUILD_DIR/unix" "${FEX_UNIX_FLAGS[@]}"
    printf '%s\n' "$FEX_FINGERPRINT" > "$FEX_CONFIGURED"
fi
cmake --build "$FEX_BUILD_DIR/arm64ec" --parallel "$JOBS" --target arm64ecfex
cmake --build "$FEX_BUILD_DIR/unix" --parallel "$JOBS" --target arm64ecfex_unixlib

test -f "$FEX_BUILD_DIR/arm64ec/Bin/libarm64ecfex.dll"
xcrun lipo "$FEX_BUILD_DIR/unix/libarm64ecfex.so" -verify_arch arm64
printf 'FEX ARM64EC built in %s\n' "$FEX_BUILD_DIR"

WINE_CONFIGURE_ENV=(
    'CC=/usr/bin/clang -arch arm64' 'CXX=/usr/bin/clang++ -arch arm64'
    'CFLAGS=-O2 -g0' 'CXXFLAGS=-O2 -g0' CROSSCFLAGS="$CROSS_FLAGS" CROSSLDFLAGS="$CROSS_LINK_FLAGS"
    ac_cv_lib_soname_freetype='@loader_path/../../libfreetype.6.dylib'
    ac_cv_lib_soname_gnutls='@loader_path/../../libgnutls.30.dylib'
    ac_cv_lib_soname_SDL2='@loader_path/../../libSDL2-2.0.0.dylib'
)
WINE_CONFIGURE_FLAGS=(
    --prefix=/usr/local --enable-archs=arm64ec,aarch64 --enable-silent-rules
    --with-mingw=llvm-mingw --disable-tests --disable-ir50_32 --without-x
    --with-freetype --with-gnutls --with-gstreamer --with-sdl
)
WINE_FINGERPRINT="$(
    {
        printf '%s\n' "$TOOLCHAIN_FINGERPRINT" "$DEPENDENCIES" "$PROVISIONING_PROFILE" \
            "${CPPFLAGS:-}" "${LDFLAGS:-}" "${LIBS:-}" \
            "${WINE_CONFIGURE_ENV[@]}" "${WINE_CONFIGURE_FLAGS[@]}"
        shasum -a 256 "$WINE_SOURCE/configure"
    } | shasum -a 256 | awk '{print $1}'
)"
if [ ! -f Makefile ] || [ ! -f config.status ] || [ ! -f .configured ] ||
    [ "$(cat .configured)" != "$WINE_FINGERPRINT" ]; then
    rm -f .configured
    # Wine's make rules cannot detect a change to compiler flags or the source path.
    if [ -f Makefile ]; then
        make -o Makefile clean
    fi
    env "${WINE_CONFIGURE_ENV[@]}" "$WINE_SOURCE/configure" "${WINE_CONFIGURE_FLAGS[@]}"
    printf '%s\n' "$WINE_FINGERPRINT" > .configured
fi

printf 'Installing into a temporary ARM64EC output directory\n'
GST_REGISTRY_CACHE="$BUILD_DIR/gstreamer-registry.bin"
mkdir -p "$(dirname "$INSTALL_DIR")"
STAGING_DIR="$(mktemp -d "$(dirname "$INSTALL_DIR")/.arm64ec.XXXXXX")"
WINE_DIR="$STAGING_DIR/runtime"
rm -f "$GST_REGISTRY_CACHE"
cleanup() {
    if [ -d "$STAGING_DIR/previous" ] && [ ! -e "$INSTALL_DIR" ]; then
        mv "$STAGING_DIR/previous" "$INSTALL_DIR" || return
    fi
    rm -rf "$STAGING_DIR"
    rm -f "$GST_REGISTRY_CACHE"
}
trap 'cleanup; rm -f "$BUILD_LOCK"' EXIT
# The loader receives its distribution signature after all modifications are complete.
make -j "$JOBS" install-lib prefix="$WINE_DIR" DESTDIR= CODESIGN_IDENTITY=-
LOADER_APP="$WINE_DIR/lib/wine/aarch64-unix/wine.app"
xcrun lipo "$LOADER_APP/Contents/MacOS/wine" -verify_arch arm64
xcrun lipo "$WINE_DIR/bin/wineserver" -verify_arch arm64
WINDOWS_DIR="$WINE_DIR/lib/wine/aarch64-windows"
test -f "$WINDOWS_DIR/ntdll.dll"
test -f "$WINE_DIR/lib/wine/aarch64-unix/ntdll.so"
FEX_DLL="$FEX_BUILD_DIR/arm64ec/Bin/libarm64ecfex.dll"
llvm-strip --strip-all -o "$WINDOWS_DIR/libarm64ecfex.dll" "$FEX_DLL"
# Keep both emulator names with a single on-disk copy.
ln -f "$WINDOWS_DIR/libarm64ecfex.dll" "$WINDOWS_DIR/xtajit64.dll"
cp "$FEX_BUILD_DIR/unix/libarm64ecfex.so" "$WINE_DIR/lib/wine/aarch64-unix/"

apply_graphics_overrides "$WINE_DIR"

printf 'Packaging native runtime dependencies\n'
bash "$PROJECT_ROOT/scripts/package-arm64ec-dependencies.sh" "$DEPENDENCIES" "$WINE_DIR"

cmp "$PROFILE_SOURCE" "$LOADER_APP/Contents/embedded.provisionprofile"
INFO_PLIST="$LOADER_APP/Contents/Info.plist"
plutil -replace CFBundleIdentifier -string "$WINE_BUNDLE_ID" "$INFO_PLIST"
plutil -replace LSSupportsGameMode -bool true "$INFO_PLIST"

runtime_fingerprint() (
    cd "$1" || exit
    {
        find . ! -path './.signed' -exec stat -f '%p %N' {} + &&
        find . -type f ! -path './.signed' -exec shasum -a 256 {} + &&
        find . -type l -exec sh -c 'for link do target=$(readlink "$link") || exit; printf "%s %s\n" "$link" "$target"; done' sh {} +
    } | LC_ALL=C sort | shasum -a 256 | awk '{print $1}'
)

UNSIGNED_FINGERPRINT="$(runtime_fingerprint "$WINE_DIR")"
SIGNING_FINGERPRINT="$(
    printf '%s\n' "$CODESIGN_IDENTITY" "$UNSIGNED_FINGERPRINT"
    shasum -a 256 "$ENTITLEMENTS_PATH" "$PROJECT_ROOT/scripts/build_arm64ec.sh"
)"
SIGNING_FINGERPRINT="$(printf '%s\n' "$SIGNING_FINGERPRINT" | shasum -a 256 | awk '{print $1}')"
SIGNED_FLAG="$INSTALL_DIR/.signed"
if [ -f "$SIGNED_FLAG" ] &&
    [ "$(sed -n '1p' "$SIGNED_FLAG")" = "$SIGNING_FINGERPRINT" ] &&
    SIGNED_FINGERPRINT="$(runtime_fingerprint "$INSTALL_DIR")" &&
    [ "$(sed -n '2p' "$SIGNED_FLAG")" = "$SIGNED_FINGERPRINT" ]; then
    printf 'Wine runtime signature is up to date.\n'
else
    printf 'Signing the Wine runtime and loader bundle\n'
    NATIVE_FILES=("$WINE_DIR/bin/wine" "$WINE_DIR/bin/wineserver" "$WINE_DIR/bin/gst-inspect-1.0"
        "$WINE_DIR"/lib/wine/aarch64-unix/*.so "$WINE_DIR"/lib/*.dylib "$WINE_DIR"/lib/gstreamer-1.0/*.dylib)
    codesign --force --timestamp=none --sign "$CODESIGN_IDENTITY" "${NATIVE_FILES[@]}"
    codesign --verify --strict "${NATIVE_FILES[@]}"
    codesign --force --timestamp=none --sign "$CODESIGN_IDENTITY" \
        --entitlements "$ENTITLEMENTS_PATH" "$LOADER_APP"
    codesign --verify --strict "$LOADER_APP"
    for element in asfdemux avdec_wmv3; do
        GST_PLUGIN_SYSTEM_PATH_1_0= GST_REGISTRY_FORK=no GST_REGISTRY="$GST_REGISTRY_CACHE" \
            GST_PLUGIN_PATH_1_0="$WINE_DIR/lib/gstreamer-1.0" \
            "$WINE_DIR/bin/gst-inspect-1.0" "$element" >/dev/null
    done
    "$WINE_DIR/bin/wine" --version
    SIGNED_FINGERPRINT="$(runtime_fingerprint "$WINE_DIR")"
    printf '%s\n' "$SIGNING_FINGERPRINT" "$SIGNED_FINGERPRINT" > "$WINE_DIR/.signed"
    if [ -d "$INSTALL_DIR" ]; then
        mv "$INSTALL_DIR" "$STAGING_DIR/previous"
    fi
    mv "$WINE_DIR" "$INSTALL_DIR"
fi
printf 'Wine ARM64EC installed in %s\n' "$INSTALL_DIR"
