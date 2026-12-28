#!/usr/bin/env bash
# Inspect the developer workstation. Missing optional tools are reported, not fatal.
set -u

DOTFILES="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
PASS=0
WARN=0
FAIL=0

ok()   { printf '  [ok]   %s\n' "$1"; PASS=$((PASS + 1)); }
warn() { printf '  [warn] %s\n' "$1"; WARN=$((WARN + 1)); }
fail() { printf '  [fail] %s\n' "$1"; FAIL=$((FAIL + 1)); }

check_command() {
    local label="$1" command_name="$2" required="${3:-optional}"
    if command -v "$command_name" >/dev/null 2>&1; then
        ok "$label: $(command -v "$command_name")"
    elif [[ "$required" == required ]]; then
        fail "$label is missing"
    else
        warn "$label is not installed"
    fi
}

printf 'Developer environment doctor\n\n'
check_command 'Homebrew' brew required
check_command 'Git' git required
check_command 'Git LFS' git-lfs
check_command 'Git diff pager' delta
check_command 'Zsh' zsh required
check_command 'Starship' starship
check_command 'GitHub CLI' gh
check_command 'Node version manager' fnm
check_command 'Node.js' node
check_command 'pnpm' pnpm
check_command 'Python manager' uv
check_command 'Python linter' ruff
check_command 'PostgreSQL client' psql
check_command 'GitHub Actions linter' actionlint
check_command '.NET SDK' dotnet
check_command 'Docker CLI' docker
check_command 'Visual Studio Code CLI' code
check_command 'direnv' direnv
check_command 'zoxide' zoxide
check_command 'lazygit' lazygit
check_command 'gitleaks' gitleaks
check_command 'Trivy' trivy required

printf '\nConfiguration\n'
for file in "$HOME/.zshenv" "$HOME/.zprofile" "$HOME/.zshrc" "$HOME/.gitconfig" "$HOME/.gitconfig.local"; do
    if [[ -e "$file" ]]; then ok "$file exists"; else warn "$file is missing"; fi
done

if git config --global --get user.email >/dev/null 2>&1; then
    email="$(git config --global --get user.email)"
    if [[ "$email" == 'you@example.com' ]]; then
        fail 'Git email is still the you@example.com placeholder'
    else
        ok 'Git email is configured'
    fi
else
    warn 'Git email is not configured; commits will be refused by useConfigOnly'
fi

if command -v gh >/dev/null 2>&1; then
    if gh auth status >/dev/null 2>&1; then ok 'GitHub CLI is authenticated'; else warn 'GitHub CLI is not authenticated (run gh auth login)'; fi
fi

if command -v docker >/dev/null 2>&1; then
    if docker info >/dev/null 2>&1; then ok 'Docker engine is reachable'; else warn 'Docker is installed but its engine is not running'; fi
fi

# Profile tools are only checked when the profile looks installed (first tool present).
profile_check() {
    local name="$1" probe="$2"; shift 2
    command -v "$probe" >/dev/null 2>&1 || { printf '  [skip] profile %s not installed\n' "$name"; return 0; }
    printf '  profile %s\n' "$name"
    local tool
    for tool in "$@"; do check_command "  $tool" "$tool"; done
}

printf '\nProfiles\n'
profile_check msp pwsh pwsh az dig
profile_check network nmap nmap mtr iperf3 dig tshark
profile_check security semgrep semgrep syft grype cosign sops age osv-scanner
profile_check sysadmin tmux tmux btop htop rsync rclone ncdu
profile_check observability alloy alloy promtool k6 grpcurl oha
profile_check backup restic restic kopia rclone

if command -v az >/dev/null 2>&1; then
    if az account show >/dev/null 2>&1; then ok 'Azure CLI is signed in'; else warn 'Azure CLI is not signed in (az login)'; fi
fi

printf '\nSummary: %s passed, %s warnings, %s failures\n' "$PASS" "$WARN" "$FAIL"
((FAIL == 0))
