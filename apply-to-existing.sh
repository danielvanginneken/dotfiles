#!/usr/bin/env bash
# Safely copy this bundle over an existing dotfiles Git checkout.
set -Eeuo pipefail

SOURCE_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${1:-$HOME/dotfiles}"
TARGET="$(cd -- "$TARGET" 2>/dev/null && pwd)" || {
    printf 'Target directory does not exist: %s\n' "${1:-$HOME/dotfiles}" >&2
    exit 1
}

if [[ "$SOURCE_ROOT" == "$TARGET" ]]; then
    printf 'Source and target are the same directory; nothing to apply.\n' >&2
    exit 1
fi

if ! git -C "$TARGET" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    printf 'Target must be an existing Git checkout: %s\n' "$TARGET" >&2
    exit 1
fi

origin="$(git -C "$TARGET" remote get-url origin 2>/dev/null || true)"
normalized_origin="${origin%.git}"
case "$normalized_origin" in
    git@github.com:danielvanginneken/dotfiles|https://github.com/danielvanginneken/dotfiles|ssh://git@github.com/danielvanginneken/dotfiles)
        ;;
    *)
        printf 'Target origin is not danielvanginneken/dotfiles: %s\n' "${origin:-<missing>}" >&2
        exit 1
        ;;
esac

STAMP="$(date +%Y%m%d-%H%M%S)"
UPDATED=0
UNCHANGED=0

while IFS= read -r -d '' source_file; do
    relative="${source_file#"$SOURCE_ROOT/"}"
    destination="$TARGET/$relative"

    if [[ -f "$destination" ]] && cmp -s "$source_file" "$destination"; then
        UNCHANGED=$((UNCHANGED + 1))
        continue
    fi

    if [[ -e "$destination" || -L "$destination" ]]; then
        backup="$destination.bak-$STAMP"
        suffix=1
        while [[ -e "$backup" || -L "$backup" ]]; do
            backup="$destination.bak-$STAMP-$suffix"
            suffix=$((suffix + 1))
        done
        mkdir -p -- "$(dirname -- "$destination")"
        mv -- "$destination" "$backup"
        printf 'backup  %s\n' "${backup#"$TARGET/"}"
    else
        mkdir -p -- "$(dirname -- "$destination")"
    fi

    cp -p -- "$source_file" "$destination"
    printf 'updated %s\n' "$relative"
    UPDATED=$((UPDATED + 1))
done < <(find "$SOURCE_ROOT" -type f ! -path "$SOURCE_ROOT/.git/*" ! -name '.DS_Store' -print0)

printf '\nApplied %s files; %s were already identical.\n' "$UPDATED" "$UNCHANGED"
printf 'Review with: git -C %q status --short\n' "$TARGET"
