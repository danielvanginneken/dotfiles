#!/usr/bin/env bash
# Update declared Homebrew dependencies without removing undeclared packages.
set -Eeuo pipefail

DOTFILES="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
PROFILES=()

while (($#)); do
    case "$1" in
        --with)
            shift
            [[ $# -gt 0 ]] || { printf '%s\n' '--with needs a value' >&2; exit 2; }
            IFS=, read -r -a _list <<<"$1"
            PROFILES+=("${_list[@]}") ;;
        --with-optional) PROFILES+=(optional) ;;
        --with-work) PROFILES+=(work) ;;
        --help|-h)
            printf 'Usage: ./scripts/update.sh [--with LIST|all]\n'
            exit 0
            ;;
        *) printf 'Unknown option: %s\n' "$1" >&2; exit 2 ;;
    esac
    shift
done

if ! command -v brew >/dev/null 2>&1; then
    printf 'Homebrew is not available on PATH.\n' >&2
    exit 1
fi

brew update
brew bundle install --file="$DOTFILES/Brewfile"
[[ -f "$HOME/Brewfile.local" ]] && brew bundle install --file="$HOME/Brewfile.local"
if [[ " ${PROFILES[*]:-} " == *" all "* ]]; then
    PROFILES=()
    for f in "$DOTFILES"/profiles/Brewfile.*; do PROFILES+=("${f##*/Brewfile.}"); done
fi
for profile in "${PROFILES[@]:-}"; do
    [[ -n "$profile" ]] || continue
    if [[ ! -f "$DOTFILES/profiles/Brewfile.$profile" ]]; then
        printf 'Unknown profile: %s\n' "$profile" >&2
        exit 2
    fi
    brew bundle install --file="$DOTFILES/profiles/Brewfile.$profile"
done

printf '\nDeclared Homebrew dependencies are up to date. No packages were uninstalled.\n'
