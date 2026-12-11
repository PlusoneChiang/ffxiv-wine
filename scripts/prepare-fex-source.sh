#!/bin/bash
# Prepare FEX with the athei, Hadron, and XTC patch series.
set -euo pipefail
export LC_ALL=C

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SOURCE="$ROOT/fex"
OUTPUT="${1:-$ROOT/temp/fex-src}"
BASE="$(git -C "$ROOT" rev-parse :fex)"
if [ "$#" -gt 1 ]; then
    echo "Usage: $0 [output-directory]" >&2
    exit 1
fi
if [ "$BASE" != 89de358992ff7d14a789010f320d067866d9697d ]; then
    echo "The current FEX patch series targets FEX-2612.1." >&2
    exit 1
fi
if [ "$(git -C "$SOURCE" rev-parse --show-toplevel 2>/dev/null || true)" != "$SOURCE" ]; then
    git -C "$ROOT" submodule update --init -- fex
fi

ATHEI_PATCHES=("$ROOT/patches/fex/athei-fex"/*.patch)
HADRON_PATCHES=("$ROOT/patches/fex/hadron-fex"/*.patch)
XTC_PATCHES=("$ROOT/patches/fex/xtc-fex"/*.patch)
RPMALLOC_PATCHES=("$ROOT/patches/fex/hadron-fex/External/rpmalloc"/*.patch)
if [ ! -f "${ATHEI_PATCHES[0]}" ] || [ ! -f "${HADRON_PATCHES[0]}" ] ||
    [ ! -f "${XTC_PATCHES[0]}" ] || [ ! -f "${RPMALLOC_PATCHES[0]}" ]; then
    echo "The FEX patch series is incomplete." >&2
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
git -C "$OUTPUT" -c user.name=ffxiv-wine -c user.email=ffxiv-wine@localhost \
    am --quiet -- "${ATHEI_PATCHES[@]}" "${HADRON_PATCHES[@]}" "${XTC_PATCHES[@]}"
git -C "$OUTPUT" submodule update --init --recursive
git -C "$OUTPUT/External/rpmalloc" -c user.name=ffxiv-wine -c user.email=ffxiv-wine@localhost \
    am --quiet -- "${RPMALLOC_PATCHES[@]}"
trap - EXIT
printf 'Prepared FEX with athei, Hadron, and XTC patches in %s\n' "$OUTPUT"
