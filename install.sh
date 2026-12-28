#!/usr/bin/env bash
# Link tracked configuration into HOME. Existing files are backed up first.
set -Eeuo pipefail

DOTFILES="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DRY_RUN=0

usage() {
    cat <<'USAGE'
Usage: ./install.sh [--dry-run] [--help]

  --dry-run  Show what would be linked without changing files.
  --help     Show this help.
USAGE
}

while (($#)); do
    case "$1" in
        --dry-run) DRY_RUN=1 ;;
        --help|-h) usage; exit 0 ;;
        *) printf 'Unknown option: %s\n' "$1" >&2; usage >&2; exit 2 ;;
    esac
    shift
done

STAMP="$(date +%Y%m%d-%H%M%S)"

backup_destination() {
    local dest="$1" backup="$1.bak-$STAMP" suffix=1
    while [[ -e "$backup" || -L "$backup" ]]; do
        backup="$1.bak-$STAMP-$suffix"
        ((suffix += 1))
    done
    if ((DRY_RUN)); then
        printf 'would backup %s -> %s\n' "$dest" "$backup"
    else
        mv -- "$dest" "$backup"
        printf 'backup      %s -> %s\n' "$dest" "$backup"
    fi
}

link_file() {
    local dest="$2" src="$DOTFILES/$1"
    if [[ ! -e "$src" ]]; then
        printf 'missing source: %s\n' "$src" >&2
        return 1
    fi

    if [[ -L "$dest" && "$(readlink "$dest")" == "$src" ]]; then
        printf 'ok          %s\n' "$dest"
        return 0
    fi

    if [[ -e "$dest" || -L "$dest" ]]; then
        backup_destination "$dest"
    fi

    if ((DRY_RUN)); then
        printf 'would link   %s -> %s\n' "$dest" "$src"
    else
        mkdir -p -- "$(dirname -- "$dest")"
        ln -s -- "$src" "$dest"
        printf 'linked      %s -> %s\n' "$dest" "$src"
    fi
}

ensure_local_file() {
    local source="$1" destination="$2" mode="$3"
    # A dangling symlink cannot serve as a config file; back it up and replace it.
    if [[ -L "$destination" && ! -e "$destination" ]]; then
        backup_destination "$destination"
    fi
    if [[ -e "$destination" || -L "$destination" ]]; then
        # Keep existing content, but restrict regular local config files to owner-only.
        if [[ -f "$destination" && ! -L "$destination" ]]; then
            chmod 600 "$destination"
        fi
        printf 'preserved   %s\n' "$destination"
        return 0
    fi
    if ((DRY_RUN)); then
        printf 'would create %s from %s\n' "$destination" "$source"
    else
        mkdir -p -- "$(dirname -- "$destination")"
        install -m "$mode" "$DOTFILES/$source" "$destination"
        printf 'created     %s\n' "$destination"
    fi
}

link_file "zsh/.zshenv" "$HOME/.zshenv"
link_file "zsh/.zprofile" "$HOME/.zprofile"
link_file "zsh/.zshrc" "$HOME/.zshrc"
link_file "git/.gitconfig" "$HOME/.gitconfig"
link_file "git/ignore" "$HOME/.config/git/ignore"
link_file "starship/starship.toml" "$HOME/.config/starship.toml"
link_file "gh/config.yml" "$HOME/.config/gh/config.yml"
link_file "vscode/settings.json" "$HOME/Library/Application Support/Code/User/settings.json"

# Local files are created from commented templates. Existing files are never overwritten.
ensure_local_file "git/.gitconfig.local.example" "$HOME/.gitconfig.local" 600
ensure_local_file "zsh/.zshrc.local.example" "$HOME/.zshrc.local" 600
ensure_local_file "ssh/config.example" "$HOME/.ssh/config" 600

if [[ -f "$HOME/.gitconfig.local" ]] && grep -Eq '^[[:space:]]*email[[:space:]]*=[[:space:]]*you@example\.com[[:space:]]*$' "$HOME/.gitconfig.local"; then
    printf '\nWARNING: ~/.gitconfig.local still contains the active placeholder you@example.com.\n' >&2
    printf 'Set your real email before committing:\n' >&2
    printf '  git config --file ~/.gitconfig.local --edit\n\n' >&2
fi

printf '\nDotfiles linking complete. Open a new terminal or run: source ~/.zshrc\n'
