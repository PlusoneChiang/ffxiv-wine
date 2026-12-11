#!/bin/bash
# Print the archive name for a built Wine runtime.
set -eu

if wine_build="$("$1" --version)" && [[ "$wine_build" =~ ^wine-([0-9][[:alnum:].+_-]*)([[:space:]]|$) ]]; then
    wine_version="${BASH_REMATCH[1]}"
else
    printf 'Could not determine the Wine version from %s\n' "$1" >&2
    exit 1
fi

# Wine may use git describe output, such as wine-11.23-34-g534e5569046.
if [[ "$wine_version" =~ ^(.+)-[0-9]+-g[[:xdigit:]]+$ ]]; then
    wine_version="${BASH_REMATCH[1]}"
fi

printf 'ffxiv-wine-%s-%s-%s.tar.xz\n' "$wine_version" "$2" "$3"
