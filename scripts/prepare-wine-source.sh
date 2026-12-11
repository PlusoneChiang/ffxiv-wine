#!/bin/bash
# Create a Wine source tree with the reviewed XOM, XTC and Hadron patch series.
set -euo pipefail
export LC_ALL=C

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SOURCE="$ROOT/winehq"
PATCH_DIR="$ROOT/patches/wine"
OUTPUT="${1:-$ROOT/temp/wine-src}"

if [ "$#" -gt 1 ]; then
    echo "Usage: $0 [output-directory]" >&2
    exit 1
fi

BASE="$(git -C "$ROOT" rev-parse :winehq)"
if [ "$BASE" != 6a4bd25bb98dd0a840bef4a5ee8e8f4e07f3a987 ]; then
    echo "The current Wine patch series targets WineHQ 11.23. Port it to the pinned WineHQ revision before building." >&2
    exit 1
fi
if [ "$(git -C "$SOURCE" rev-parse --show-toplevel 2>/dev/null || true)" != "$SOURCE" ]; then
    git -C "$ROOT" submodule update --init -- winehq
fi
XOM_PATCHES=("$PATCH_DIR/xom-wine"/*.patch)
XTC_PATCHES=("$PATCH_DIR/xtc-wine"/*.patch)
HADRON_PATCHES=("$PATCH_DIR/hadron-wine"/*.patch)
if [ ! -f "${XOM_PATCHES[0]}" ] || [ ! -f "${XTC_PATCHES[0]}" ] || [ ! -f "${HADRON_PATCHES[0]}" ]; then
    echo "The XOM, XTC and Hadron Wine patch series are required." >&2
    exit 1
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
    am --quiet -- "${XOM_PATCHES[@]}" "${XTC_PATCHES[@]}" "${HADRON_PATCHES[@]}"
trap - EXIT
printf 'Prepared WineHQ with XOM, XTC and Hadron patches in %s\n' "$OUTPUT"
