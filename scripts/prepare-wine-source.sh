#!/bin/bash
# Create a Wine source tree with the reviewed XOM, XTC and Hadron patch series.
set -euo pipefail
export LC_ALL=C

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SOURCE="$ROOT/winehq"
PATCH_DIR="$ROOT/patches/wine"
OUTPUT="${1:-$ROOT/temp/wine-src}"

if [ "$#" -gt 1 ]; then
    echo "Usage: $0 [output-directory | --for-build]" >&2
    exit 1
fi

BASE="$(git -C "$ROOT" rev-parse :winehq)"
if [ "$BASE" != a2dbe4e6354dfa797077a08d9674ddd274530a98 ]; then
    echo "The current Wine patch series targets WineHQ 12.0-rc2. Port it to the pinned WineHQ revision before building." >&2
    exit 1
fi
if [ "$(git -C "$SOURCE" rev-parse --show-toplevel 2>/dev/null || true)" != "$SOURCE" ]; then
    git -C "$ROOT" submodule update --init -- winehq >&2
fi
XOM_PATCHES=("$PATCH_DIR/xom-wine"/*.patch)
XTC_PATCHES=("$PATCH_DIR/xtc-wine"/*.patch)
HADRON_PATCHES=("$PATCH_DIR/hadron-wine"/*.patch)
if [ ! -f "${XOM_PATCHES[0]}" ] || [ ! -f "${XTC_PATCHES[0]}" ] || [ ! -f "${HADRON_PATCHES[0]}" ]; then
    echo "The XOM, XTC and Hadron Wine patch series are required." >&2
    exit 1
fi
PATCHES=("${XOM_PATCHES[@]}" "${XTC_PATCHES[@]}" "${HADRON_PATCHES[@]}")

source_fingerprint() {
    {
        printf '%s\n' "$BASE"
        shasum -a 256 "${PATCHES[@]}"
    } | git -C "$ROOT" hash-object --stdin
}

if [ "${1:-}" = --for-build ]; then
    FINGERPRINT="$(source_fingerprint)"
    OUTPUT="$ROOT/temp/wine-sources/$FINGERPRINT"
    if [ -f "$OUTPUT/.git/ffxiv-wine-ready" ]; then
        printf '%s\n' "$OUTPUT"
        exit 0
    fi
fi

mkdir -p "$(dirname "$OUTPUT")"
if ! mkdir "$OUTPUT"; then
    echo "Choose an output directory that does not exist: $OUTPUT" >&2
    exit 1
fi
trap 'rm -rf -- "$OUTPUT"' EXIT
git clone --quiet --shared --no-checkout -- "$SOURCE" "$OUTPUT"
git -C "$OUTPUT" checkout --quiet --detach "$BASE"
git -C "$OUTPUT" -c user.name='ffxiv-wine' -c user.email='ffxiv-wine@localhost' \
    am --quiet -- "${PATCHES[@]}" >&2
if [ "${1:-}" = --for-build ]; then
    if [ "$FINGERPRINT" != "$(source_fingerprint)" ]; then
        echo "Wine patches changed during source preparation. Run the build again." >&2
        exit 1
    fi
    touch "$OUTPUT/.git/ffxiv-wine-ready"
fi
trap - EXIT
if [ "${1:-}" = --for-build ]; then
    printf 'Prepared WineHQ with XOM, XTC and Hadron patches in %s\n' "$OUTPUT" >&2
    printf '%s\n' "$OUTPUT"
else
    printf 'Prepared WineHQ with XOM, XTC and Hadron patches in %s\n' "$OUTPUT"
fi
