#!/usr/bin/env bash
# Local repository validation; does not install dependencies or mutate files.
set -Eeuo pipefail

DOTFILES="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

printf 'Checking Bash scripts...\n'
while IFS= read -r -d '' file; do
    bash -n "$file"
done < <(find "$DOTFILES" -type f -name '*.sh' -print0)

if command -v zsh >/dev/null 2>&1; then
    printf 'Checking Zsh scripts...\n'
    for file in "$DOTFILES/zsh/.zshenv" "$DOTFILES/zsh/.zprofile" "$DOTFILES/zsh/.zshrc" \
        "$DOTFILES/zsh/aliases.zsh" "$DOTFILES/zsh/functions.zsh"; do
        zsh -n "$file"
    done
else
    printf 'Skipping Zsh syntax checks (zsh is not installed).\n'
fi

if command -v shellcheck >/dev/null 2>&1; then
    printf 'Running ShellCheck...\n'
    find "$DOTFILES" -type f -name '*.sh' -print0 | xargs -0 shellcheck
else
    printf 'Skipping ShellCheck (not installed).\n'
fi

if command -v python3 >/dev/null 2>&1; then
    printf 'Checking VS Code JSON...\n'
    python3 -m json.tool "$DOTFILES/vscode/settings.json" >/dev/null
    printf 'Checking Starship TOML...\n'
    python3 - "$DOTFILES/starship/starship.toml" <<'PY'
import sys
try:
    import tomllib
except ModuleNotFoundError:
    print("Python tomllib unavailable; install Python 3.11+ to validate TOML.")
    raise SystemExit(0)
with open(sys.argv[1], "rb") as handle:
    tomllib.load(handle)
PY
fi

if command -v actionlint >/dev/null 2>&1; then
    printf 'Checking GitHub Actions workflow...\n'
    actionlint "$DOTFILES/.github/workflows/validate.yml"
fi

if command -v ruby >/dev/null 2>&1; then
    printf 'Checking Brewfile Ruby syntax...\n'
    ruby -c "$DOTFILES/Brewfile" >/dev/null
    for brewfile in "$DOTFILES"/profiles/Brewfile.*; do
        ruby -c "$brewfile" >/dev/null
    done
fi

if command -v git >/dev/null 2>&1 && [[ -d "$DOTFILES/.git" ]]; then
    printf 'Checking whitespace errors...\n'
    git -C "$DOTFILES" diff --check
fi

printf '\nValidation passed.\n'
