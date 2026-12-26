#!/bin/bash
# Prepare FEX with the athei, Hadron, and XTC patch series.
set -euo pipefail
export LC_ALL=C

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SOURCE="$ROOT/fex"
OUTPUT="${1:-$ROOT/temp/fex-src}"
BASE="$(git -C "$ROOT" rev-parse :fex)"
if [ "$#" -gt 1 ]; then
    echo "Usage: $0 [output-directory | --for-build]" >&2
    exit 1
fi
if [ "$BASE" != 89de358992ff7d14a789010f320d067866d9697d ]; then
    echo "The current FEX patch series targets FEX-2612.1." >&2
    exit 1
fi
if [ "$(git -C "$SOURCE" rev-parse --show-toplevel 2>/dev/null || true)" != "$SOURCE" ]; then
    git -C "$ROOT" submodule update --init -- fex >&2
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

source_fingerprint() (
    cd "$ROOT"
    printf '%s\n' "$BASE"
    shasum -a 256 "${ATHEI_PATCHES[@]#"$ROOT/"}" "${HADRON_PATCHES[@]#"$ROOT/"}" \
        "${XTC_PATCHES[@]#"$ROOT/"}" "${RPMALLOC_PATCHES[@]#"$ROOT/"}"
)

if [ "${1:-}" = --for-build ]; then
    FINGERPRINT="$(source_fingerprint | git -C "$ROOT" hash-object --stdin)"
    OUTPUT="$ROOT/temp/fex-sources/$FINGERPRINT"
    if [ -f "$OUTPUT/.git/ffxiv-fex-ready" ]; then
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
git -C "$OUTPUT" -c maintenance.auto=false -c gc.auto=0 \
    -c user.name=ffxiv-wine -c user.email=ffxiv-wine@localhost \
    am --quiet -- "${ATHEI_PATCHES[@]}" "${HADRON_PATCHES[@]}" "${XTC_PATCHES[@]}" >&2
git -C "$OUTPUT" submodule update --init --recursive >&2
git -C "$OUTPUT/External/rpmalloc" -c user.name=ffxiv-wine -c user.email=ffxiv-wine@localhost \
    am --quiet -- "${RPMALLOC_PATCHES[@]}" >&2
if [ "${1:-}" = --for-build ]; then
    if [ "$FINGERPRINT" != "$(source_fingerprint | git -C "$ROOT" hash-object --stdin)" ]; then
        echo "FEX patches changed during source preparation. Run the build again." >&2
        exit 1
    fi
    touch "$OUTPUT/.git/ffxiv-fex-ready"
fi
trap - EXIT
if [ "${1:-}" = --for-build ]; then
    printf 'Prepared FEX with athei, Hadron, and XTC patches in %s\n' "$OUTPUT" >&2
    printf '%s\n' "$OUTPUT"
else
    printf 'Prepared FEX with athei, Hadron, and XTC patches in %s\n' "$OUTPUT"
fi
