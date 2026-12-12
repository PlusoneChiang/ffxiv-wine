# 共用圖形套件選擇、架構驗證與安裝。

select_graphics_overrides() {
    local project_root=$1 source
    GRAPHICS_ARCH=$2
    GRAPHICS_BACKEND=${3:-dxmt}
    case "$GRAPHICS_BACKEND" in
        dxmt|mullion) ;;
        *) printf 'Unknown graphics backend: %s (expected dxmt or mullion)\n' "$GRAPHICS_BACKEND" >&2; return 1 ;;
    esac
    case "$GRAPHICS_ARCH" in
        aarch64) GRAPHICS_MACH_ARCH=arm64 ;;
        x86_64) GRAPHICS_MACH_ARCH=x86_64 ;;
        *) printf 'Unsupported graphics architecture: %s\n' "$GRAPHICS_ARCH" >&2; return 1 ;;
    esac

    GRAPHICS_WINDOWS_DIR="$project_root/overrides/$GRAPHICS_BACKEND/$GRAPHICS_ARCH-windows"
    GRAPHICS_UNIX_DIR="$project_root/overrides/$GRAPHICS_BACKEND/$GRAPHICS_ARCH-unix"
    GRAPHICS_DLLS=(d3d10core.dll d3d11.dll dxgi.dll nvapi64.dll nvngx.dll winemetal.dll)
    GRAPHICS_WINDOWS_SOURCES=()
    for source in "${GRAPHICS_DLLS[@]}"; do
        GRAPHICS_WINDOWS_SOURCES+=("$GRAPHICS_WINDOWS_DIR/$source")
    done
    if [ "$GRAPHICS_ARCH" = x86_64 ]; then
        GRAPHICS_WINDOWS_SOURCES+=("$project_root/overrides/lib/x86_64-windows/d3dcompiler_47.dll")
    fi
}

validate_graphics_overrides() {
    local runtime=${1:-} source winemetal="$GRAPHICS_UNIX_DIR/winemetal.so"
    for source in "${GRAPHICS_WINDOWS_SOURCES[@]}"; do
        if [ -n "$runtime" ]; then
            source="$runtime/lib/wine/$GRAPHICS_ARCH-windows/${source##*/}"
        fi
        if [ "$GRAPHICS_ARCH" = aarch64 ]; then
            if ! llvm-readobj --file-headers "$source" | grep -Fx 'Format: COFF-ARM64X' >/dev/null; then
                printf 'Expected an ARM64X DLL at %s\n' "$source" >&2
                return 1
            fi
        elif ! file -b "$source" | grep -E '^PE32\+.*DLL.*x86-64' >/dev/null; then
            printf 'Expected an x86_64 PE DLL at %s\n' "$source" >&2
            return 1
        fi
    done
    if [ -n "$runtime" ]; then
        winemetal="$runtime/lib/wine/$GRAPHICS_ARCH-unix/winemetal.so"
    fi
    xcrun lipo -verify_arch "$GRAPHICS_MACH_ARCH" "$winemetal"
}

graphics_override_fingerprint() {
    printf '%s\n' "$GRAPHICS_BACKEND"
    shasum -a 256 "${GRAPHICS_WINDOWS_SOURCES[@]}" "$GRAPHICS_UNIX_DIR/winemetal.so"
}

graphics_windows_match() {
    local wine_dir=$1 source
    for source in "${GRAPHICS_WINDOWS_SOURCES[@]}"; do
        cmp -s "$source" "$wine_dir/lib/wine/$GRAPHICS_ARCH-windows/${source##*/}" || return 1
    done
}

apply_graphics_overrides() {
    local wine_dir=$1 source winemetal="$1/lib/wine/$GRAPHICS_ARCH-unix/winemetal.so"
    printf 'Applying %s %s graphics overrides\n' "$GRAPHICS_ARCH" "$GRAPHICS_BACKEND"
    # Copy bytes to avoid carrying download quarantine attributes into the runtime.
    for source in "${GRAPHICS_WINDOWS_SOURCES[@]}"; do
        cat "$source" > "$wine_dir/lib/wine/$GRAPHICS_ARCH-windows/${source##*/}" || return 1
    done
    cat "$GRAPHICS_UNIX_DIR/winemetal.so" > "$winemetal" || return 1
    chmod 755 "$winemetal" || return 1
    printf '%s\n' "$GRAPHICS_BACKEND" > "$wine_dir/.graphics-backend"
}
