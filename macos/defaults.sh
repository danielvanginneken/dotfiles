#!/usr/bin/env bash
# Optional, low-risk Finder preferences. Nothing is changed without --apply.
set -Eeuo pipefail

if [[ "$(uname -s)" != "Darwin" ]]; then
    printf 'This script only supports macOS.\n' >&2
    exit 1
fi

if [[ "${1:-}" != "--apply" ]]; then
    cat <<'USAGE'
No changes made.
Review this script, then run: ./macos/defaults.sh --apply

It enables visible file extensions and Finder path/status bars.
USAGE
    exit 0
fi

defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true
killall Finder 2>/dev/null || true
printf 'Applied Finder developer-friendly preferences.\n'
