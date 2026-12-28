#!/usr/bin/env bash
# Install Homebrew packages (optional groups on request) and link dotfiles.
set -Eeuo pipefail

DOTFILES="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
SKIP_BREW=0
SKIP_LINK=0
PROFILES=()
DRY_RUN=0

usage() {
    cat <<'USAGE'
Usage: ./scripts/bootstrap.sh [options]

  --skip-brew       Do not install Homebrew packages.
  --skip-link       Do not create dotfile symlinks.
  --with LIST       Also install profiles/Brewfile.<name> for each name in the
                    comma-separated LIST, or 'all'. Profiles: msp, network,
                    security, sysadmin, observability, backup, lab, work, optional.
  --with-optional   Alias for --with optional.
  --with-work       Alias for --with work.
  --dry-run         Print the actions without changing the machine.
  --help            Show this help.

The script does not install Homebrew or Xcode Command Line Tools automatically.
USAGE
}

while (($#)); do
    case "$1" in
        --skip-brew) SKIP_BREW=1 ;;
        --skip-link) SKIP_LINK=1 ;;
        --with)
            shift
            [[ $# -gt 0 ]] || { printf '%s\n' '--with needs a value' >&2; exit 2; }
            IFS=, read -r -a _list <<<"$1"
            PROFILES+=("${_list[@]}") ;;
        --with-optional) PROFILES+=(optional) ;;
        --with-work) PROFILES+=(work) ;;
        --dry-run) DRY_RUN=1 ;;
        --help|-h) usage; exit 0 ;;
        *) printf 'Unknown option: %s\n' "$1" >&2; usage >&2; exit 2 ;;
    esac
    shift
done

if [[ "$(uname -s)" != "Darwin" ]]; then
    printf 'This bootstrap is designed for macOS. Use install.sh for symlinking on other systems.\n' >&2
    exit 1
fi

# Find Homebrew even when this script is launched before .zprofile is loaded.
if ! command -v brew >/dev/null 2>&1; then
    if [[ -x /opt/homebrew/bin/brew ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [[ -x /usr/local/bin/brew ]]; then
        eval "$(/usr/local/bin/brew shellenv)"
    fi
fi

if ((SKIP_BREW == 0)); then
    if ! command -v brew >/dev/null 2>&1; then
        cat >&2 <<'MESSAGE'
Homebrew is not installed or is not on PATH.
Install it using the official instructions: https://brew.sh/
Then install Xcode Command Line Tools with: xcode-select --install
Re-run this script afterwards.
MESSAGE
        exit 1
    fi

    if ! xcode-select -p >/dev/null 2>&1; then
        printf 'Xcode Command Line Tools are required. Run: xcode-select --install\n' >&2
        exit 1
    fi

    run_bundle() {
        local file="$1"
        [[ -f "$file" ]] || return 0
        if ((DRY_RUN)); then
            printf 'would run: brew bundle install --file=%q\n' "$file"
        else
            brew bundle install --file="$file"
        fi
    }

    run_bundle "$DOTFILES/Brewfile"
    [[ -f "$HOME/Brewfile.local" ]] && run_bundle "$HOME/Brewfile.local"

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
        run_bundle "$DOTFILES/profiles/Brewfile.$profile"
    done
else
    printf 'Skipping Homebrew package installation.\n'
fi

if ((SKIP_LINK == 0)); then
    if ((DRY_RUN)); then
        "$DOTFILES/install.sh" --dry-run
    else
        "$DOTFILES/install.sh"
    fi
else
    printf 'Skipping dotfile linking.\n'
fi

if ((DRY_RUN)); then
    printf '\nDry run complete; no changes were made.\n'
else
    printf '\nBootstrap complete. Run ./scripts/doctor.sh to inspect the environment.\n'
fi
