#!/usr/bin/env bash
# Update declared Homebrew dependencies without removing undeclared packages.
set -Eeuo pipefail

DOTFILES="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
WITH_OPTIONAL=0
WITH_WORK=0

while (($#)); do
    case "$1" in
        --with-optional) WITH_OPTIONAL=1 ;;
        --with-work) WITH_WORK=1 ;;
        --help|-h)
            printf 'Usage: ./scripts/update.sh [--with-optional] [--with-work]\n'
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
if ((WITH_OPTIONAL)); then
    brew bundle install --file="$DOTFILES/Brewfile.optional"
fi
if ((WITH_WORK)); then
    brew bundle install --file="$DOTFILES/Brewfile.work"
fi

printf '\nDeclared Homebrew dependencies are up to date. No packages were uninstalled.\n'
