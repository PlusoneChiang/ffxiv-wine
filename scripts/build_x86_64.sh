#!/bin/bash
# Build Wine, strip, and sign a reusable runtime bundle.

set -eo pipefail

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
export WINE_DIR="${WINE_DIR:-$PROJECT_ROOT/wine/x86_64}"
SCRIPT_DIR="$PROJECT_ROOT/scripts"
ENTITLEMENTS_PATH="$SCRIPT_DIR/entitlements.mac.plist"
SIGNED_FLAG="$WINE_DIR/.signed"
OVERRIDES_DIR="$PROJECT_ROOT/overrides/lib/wine"
X86_DLLS=(d3d10core.dll d3d11.dll d3dcompiler_47.dll dxgi.dll nvapi64.dll nvngx.dll winemetal.dll)
X86_WINEMETAL="$OVERRIDES_DIR/x86_64-unix/winemetal.so"
X86_WINDOWS_DIR="$WINE_DIR/lib/wine/x86_64-windows"
X86_UNIX_DIR="$WINE_DIR/lib/wine/x86_64-unix"

if [ -z "${CSC_NAME:-}" ]; then
  echo "❌ CSC_NAME is required to sign Wine."
  exit 1
fi

if [ ! -f "$ENTITLEMENTS_PATH" ]; then
  echo "❌ Entitlements not found at $ENTITLEMENTS_PATH"
  exit 1
fi

for dll in "${X86_DLLS[@]}"; do
  override="$OVERRIDES_DIR/x86_64-windows/$dll"
  if ! file -b "$override" | grep -Eq '^PE32\+.*DLL.*x86-64'; then
    echo "Expected an x86_64 PE DLL at $override" >&2
    exit 1
  fi
done
if ! xcrun lipo -verify_arch x86_64 "$X86_WINEMETAL"; then
  echo "Expected an x86_64 Mach-O library at $X86_WINEMETAL" >&2
  exit 1
fi

echo "🍷 Building Wine..."
export MACOSX_DEPLOYMENT_TARGET="${MACOSX_DEPLOYMENT_TARGET:-13.5}"
NIX_BUILD="$(command -v nix-build || true)"
NIX_BUILD="${NIX_BUILD:-/nix/var/nix/profiles/default/bin/nix-build}"

if [ ! -x "$NIX_BUILD" ]; then
  echo "Nix is required to build x86_64 Wine." >&2
  exit 1
fi
if [ -z "${WINE_SOURCE:-}" ]; then
  WINE_SOURCE="$("$SCRIPT_DIR/prepare-wine-source.sh" --for-build)"
fi
if [ ! -x "$WINE_SOURCE/configure" ]; then
  echo "Wine configure is missing at $WINE_SOURCE/configure. Set WINE_SOURCE to a prepared source tree." >&2
  exit 1
fi
WINE_SOURCE="$(cd "$WINE_SOURCE" && pwd)"
mkdir -p "$PROJECT_ROOT/temp"

CPU_COUNT=$(sysctl -n hw.ncpu 2>/dev/null || echo 4)
"$NIX_BUILD" "$SCRIPT_DIR/default.nix" --out-link "$PROJECT_ROOT/temp/result" \
  --max-jobs "$CPU_COUNT" --argstr darwinMinVersion "$MACOSX_DEPLOYMENT_TARGET" \
  --argstr wineSource "$WINE_SOURCE"
"$NIX_BUILD" "$SCRIPT_DIR/default.nix" -A gstreamerPlugins \
  --out-link "$PROJECT_ROOT/temp/x86_64-gstreamer-plugins" \
  --argstr darwinMinVersion "$MACOSX_DEPLOYMENT_TARGET" --argstr wineSource "$WINE_SOURCE"
"$SCRIPT_DIR/package-runtime.sh"

if [ ! -f "$WINE_DIR/lib/wine/x86_64-unix/ntdll.so" ]; then
  echo "❌ x86_64 Wine build output not found at $WINE_DIR"
  exit 1
fi
for dylib in libSDL2-2.0.0.dylib libSDL3.dylib; do
  if ! xcrun lipo -verify_arch x86_64 "$WINE_DIR/lib/$dylib"; then
    echo "Expected an x86_64 SDL library at $WINE_DIR/lib/$dylib" >&2
    exit 1
  fi
done

overrides_match_build() {
  local dll
  for dll in "${X86_DLLS[@]}"; do
    cmp -s "$OVERRIDES_DIR/x86_64-windows/$dll" "$X86_WINDOWS_DIR/$dll" || return 1
  done
  codesign --verify --strict "$WINE_DIR/bin/wine" "$WINE_DIR/bin/wineserver" 2>/dev/null || return 1
  find "$WINE_DIR" -type f \( -name "*.dylib" -o -name "*.so" -o -perm -111 \) \
    -exec codesign --verify --strict {} + 2>/dev/null
}

SIGNING_FINGERPRINT="$(
  printf '%s\n' "$CSC_NAME"
  cat "$WINE_DIR/.packaged-nix-output"
  shasum -a 256 "$ENTITLEMENTS_PATH" "$SCRIPT_DIR/build_x86_64.sh"
  cd "$OVERRIDES_DIR" &&
    shasum -a 256 "${X86_DLLS[@]/#/x86_64-windows/}" x86_64-unix/winemetal.so
)"
SIGNING_FINGERPRINT="$(printf '%s\n' "$SIGNING_FINGERPRINT" | shasum -a 256 | awk '{print $1}')"
if [ -f "$SIGNED_FLAG" ] && [ "$(cat "$SIGNED_FLAG")" = "$SIGNING_FINGERPRINT" ] && \
    overrides_match_build; then
  echo "Wine runtime signature is up to date."
  exit 0
fi
rm -f "$SIGNED_FLAG"

echo "✂️  Stripping Wine binaries..."
find "$WINE_DIR" -type f -name "*.dylib" -exec strip -x {} \; || true
find "$WINE_DIR" -type f -name "*.so" -exec strip -x {} \; || true

echo 'Applying x86_64 DXMT overrides...'
for dll in "${X86_DLLS[@]}"; do
  cat "$OVERRIDES_DIR/x86_64-windows/$dll" > "$X86_WINDOWS_DIR/$dll"
done
cat "$X86_WINEMETAL" > "$X86_UNIX_DIR/winemetal.so"
chmod 755 "$X86_UNIX_DIR/winemetal.so"

echo "🔐 Signing Wine binaries..."
find "$WINE_DIR" -type f \( -name "*.dylib" -o -name "*.so" -o -perm -111 \) -print0 \
  | xargs -0 -P "$CPU_COUNT" -n 1 codesign --force --timestamp=none --options runtime \
      --entitlements "$ENTITLEMENTS_PATH" --sign "$CSC_NAME"
codesign --verify --strict "$X86_UNIX_DIR/winemetal.so"

printf '%s\n' "$SIGNING_FINGERPRINT" > "$SIGNED_FLAG"
echo "✅ Wine build + signing complete at $WINE_DIR."
