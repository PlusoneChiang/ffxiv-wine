#!/bin/bash
# 精簡版的 GStreamer 打包腳本
# 只包含 FFXIV 過場動畫所需的最小插件集

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

nixResult="$PROJECT_ROOT/temp/result"
sourceDir="$nixResult/nix/store"
plugins="$PROJECT_ROOT/temp/x86_64-gstreamer-plugins"
targetDir="${WINE_DIR:-$PROJECT_ROOT/wine/x86_64}"
receipt="$targetDir/.packaged-nix-output"

if [[ ! -L "$nixResult" || ! -d "$sourceDir" || ! -L "$plugins" || ! -d "$plugins" ]]; then
    echo "error: Missing Wine or GStreamer build output. Run scripts/build_x86_64.sh first." >&2
  exit 1
fi

nixResultTarget=$(readlink "$nixResult")
pluginResultTarget=$(readlink "$plugins")
packageInputs=$(printf '%s\n' "$nixResultTarget" "$pluginResultTarget")

if [[ -e "$receipt" && -f "$targetDir/lib/wine/x86_64-unix/ntdll.so" &&
      -f "$targetDir/lib/libSDL2-2.0.0.dylib" && -f "$targetDir/lib/libSDL3.dylib" ]]; then
  current_content=$(<"$receipt")
  if [[ "$current_content" == "$packageInputs" ]]; then
    echo "note: The last built wine package matches the current one. No changes made."
    exit 0
  fi
fi

echo "note: Packaging wine with minimal GStreamer plugins..."

subDir=$(find "$sourceDir" -type d -mindepth 1 -maxdepth 1 | head -n 1)

rm -rf "$targetDir"
mkdir -p "$targetDir"
cp -R "$subDir/"* "$targetDir" || exit 1
chmod -R u+w "$targetDir"
mkdir -p "$targetDir/lib/gstreamer-1.0"
cp -L "$plugins"/*.dylib "$targetDir/lib/gstreamer-1.0/" || exit 1
chmod u+w "$targetDir/lib/gstreamer-1.0/"*.dylib || exit 1

libDir="$targetDir/lib"
mkdir -p "$libDir"
processedLibs=()

# Strip existing code signatures before modifying binaries to avoid warnings
# install_name_tool will otherwise print that changes invalidate the signature.
find "$targetDir" -type f \
    \( -name "*.dylib" -o -name "*.so" -o -perm -111 \) \
    -exec sh -c 'codesign --remove-signature "$1" 2>/dev/null || true' _ {} \;

is_processed() {
    local libName=$1
    for processedLib in "${processedLibs[@]}"; do
        if [[ "$processedLib" == "$libName" ]]; then
            return 0
        fi
    done
    return 1
}

extract_rpaths() {
    local file=$1
    otool -l "$file" | awk '/cmd LC_RPATH/ { getline; getline; if($2 ~ /\/nix\/store/) print $2 }'
}

extract_dependencies() {
    local dylib=$1
    otool -l "$dylib" | awk '/cmd LC_LOAD_DYLIB/ { getline; getline; if($2 ~ /\/nix\/store/ && $2 ~ /\.dylib$/) print $2 }'
}

resolve_symlink_path() {
    local symlinkPath=$1
    local symlinkDir=$(dirname "$symlinkPath")
    local symlinkBaseName=$(basename "$(readlink "$symlinkPath")")
    echo "$(cd "$symlinkDir" && pwd -P)/$symlinkBaseName"
}

remove_nix_rpaths() {
    local file=$1
    local rpaths_to_remove=$(otool -l "$file" | awk '/cmd LC_RPATH/ { getline; getline; if($2 ~ /\/nix\/store/) print $2 }')

    for rpath in $rpaths_to_remove; do
        install_name_tool -delete_rpath "$rpath" "$file"
    done
}

process_dylib_dependecy() {
    local dylibPath=$1
    local dylibName=$(basename "$dylibPath")

    if is_processed "$dylibName"; then
        return 0
    fi
    processedLibs+=("$dylibName")

    if [[ -L "$dylibPath" ]]; then
        local targetName=$(readlink "$dylibPath")
        ln -s "$targetName" "$libDir/$dylibName"
        process_dylib_dependecy "$(resolve_symlink_path "$dylibPath")"
        return
    else
        cp "$dylibPath" "$libDir"
        chmod +w "$libDir/$dylibName"
        install_name_tool -id "@rpath/$dylibName" "$libDir/$dylibName"
    fi

    local dependencies=$(extract_dependencies "$libDir/$dylibName")
    for dep in $dependencies; do
        local depName=$(basename "$dep")
        install_name_tool -change "$dep" "@rpath/$depName" "$libDir/$dylibName"
        process_dylib_dependecy "$dep"
    done

    local dylibRpaths=$(extract_rpaths "$libDir/$dylibName")
    while read -r rpath; do
        if [[ -d "$rpath" ]]; then
            for dep in "$rpath"/*.dylib; do
                if [[ -f "$dep" ]]; then
                    local depName=$(basename "$dep")
                    install_name_tool -change "$dep" "@rpath/$depName" "$libDir/$dylibName"
                    process_dylib_dependecy "$dep"
                fi
            done
        fi
    done <<< "$dylibRpaths"

    remove_nix_rpaths "$libDir/$dylibName"
}

process_binary() {
    local binaryPath=$1
    local binaryName=$(basename "$binaryPath")

    install_name_tool -id "$binaryName" "$binaryPath"

    local dependencies=$(extract_dependencies "$binaryPath")
    for dep in $dependencies; do
        local depName=$(basename "$dep")
        install_name_tool -change "$dep" "@rpath/$depName" "$binaryPath"
        process_dylib_dependecy "$dep"
    done

    local binaryRpaths=$(extract_rpaths "$binaryPath")
    while read -r rpath; do
        if [[ -d "$rpath" ]]; then
            for dep in "$rpath"/*.dylib; do
                if [[ -f "$dep" ]]; then
                    local depName=$(basename "$dep")
                    install_name_tool -change "$dep" "@rpath/$depName" "$binaryPath"
                    process_dylib_dependecy "$dep"
                fi
            done
        fi
    done <<< "$binaryRpaths"

    remove_nix_rpaths "$binaryPath"

    install_name_tool -add_rpath "@executable_path/../lib" "$binaryPath"
    install_name_tool -add_rpath "@loader_path/../.." "$binaryPath"
}

# Nix wraps gst-inspect with a shell script that points back into /nix/store.
# Package the wrapped Mach-O itself so the released runtime is self-contained.
gstInspect="$targetDir/bin/gst-inspect-1.0"
if [[ -f "$gstInspect" ]] && ! file "$gstInspect" | grep -q "Mach-O"; then
    gstInspectBinary=$(sed -n 's|^exec -a "\$0" "\([^"]*\.gst-inspect-1\.0-wrapped\)".*|\1|p' "$gstInspect")
    if [[ ! -f "$gstInspectBinary" ]]; then
        echo "error: Could not resolve the gst-inspect-1.0 Nix wrapper."
        exit 1
    fi
    cp "$gstInspectBinary" "$gstInspect"
    chmod +w,+x "$gstInspect"
fi

find "$targetDir" -type f | while read file; do
    if [[ -d "$file" ]]; then
        continue
    fi
    if [[ "$file" == *".dylib" || "$file" == *".so" || -x "$file" ]]; then
        process_binary "$file"
    fi
done

printf '%s\n' "$packageInputs" > "$receipt"
