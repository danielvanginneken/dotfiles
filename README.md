# dotfiles

A reproducible macOS developer workstation: Zsh, Starship, Git, GitHub CLI,
Visual Studio Code, Homebrew, .NET, Node.js, Python, Docker, database clients,
and optional infrastructure tooling.

The repository is deliberately split into **shared configuration** and
**machine-local configuration**. Email addresses, tokens, credentials, signing
keys, work paths, and private environment variables never belong in this repo.

## What this provisions

| Area | Tools |
|---|---|
| Shell | Zsh, Starship, fzf, zoxide, direnv |
| Git | Git, delta, Git LFS, lazygit, global ignores, safe defaults |
| JavaScript / TypeScript | fnm, Node.js (installed separately), pnpm, Yarn, Vite+, Watchman |
| .NET | .NET SDK, C# Dev Kit, CSharpier extension |
| Python | uv, Python (installed separately), Ruff, Pylance |
| Containers | Docker Desktop, Docker CLI, lazydocker |
| Data | PostgreSQL CLI (`psql`, `pgcli`), Redis, DBeaver, Redis Insight |
| Mobile | Android platform tools, scrcpy, CocoaPods, Watchman |
| Quality / security | ShellCheck, shfmt, gitleaks, EditorConfig, ESLint, Prettier |
| Editor | VS Code settings and extensions for the stacks above |
| Security | Trivy and gitleaks (core); Semgrep, Checkov, Syft, Grype, Cosign, SOPS, age (`security` profile) |
| Optional infra | act, Go |

Databases are provided as local tooling and clients; this setup does **not**
automatically start persistent database services. Prefer project-level Docker
Compose files for PostgreSQL, Redis, and other services.

## Fresh Mac installation

1. Install Xcode Command Line Tools:

   ```bash
   xcode-select --install
   ```

2. Install [Homebrew](https://brew.sh/) using its official instructions.
3. Clone the repository:

   ```bash
   git clone https://github.com/danielvanginneken/dotfiles.git ~/dotfiles
   cd ~/dotfiles
   ```

4. Bootstrap packages and link configuration:

   ```bash
   ./scripts/bootstrap.sh
   ```

5. Configure the machine-local Git identity (required before committing):

   ```bash
   git config --file ~/.gitconfig.local --edit
   ```

6. Authenticate the GitHub CLI:

   ```bash
   gh auth login
   ```

7. Install a Node.js LTS runtime and a Python interpreter:

   ```bash
   fnm install --lts
   fnm default lts-latest
   uv python install 3.13
   ```

8. Start Docker Desktop once from Applications, accept its terms, then verify:

   ```bash
   docker info
   dotnet --info
   node --version
   pnpm --version
   uv --version
   ```

The bootstrap script does not install Homebrew or Xcode Command Line Tools for
you. It checks for them and explains what is missing. Docker Desktop may require
additional first-run approval and its own terms acceptance. Docker Desktop is
free for personal use, education, and small businesses that meet both of its
published size thresholds; check your employer’s licensing before using it for
commercial work at a larger organization.

## Apply this version to an existing checkout

When using the downloadable full-environment bundle rather than cloning this
repository fresh, extract it to a temporary directory and run:

```bash
/path/to/extracted-dotfiles/apply-to-existing.sh ~/dotfiles
cd ~/dotfiles
git status --short
./scripts/validate.sh
```

The apply script only accepts a Git checkout whose `origin` is
`github.com/danielvanginneken/dotfiles`. It backs up every changed destination
file inside the checkout and does not touch the checkout’s `.git` directory.
Review the resulting diff before committing it.

## Profiles

The core `Brewfile` is for every Mac. Role-specific tooling lives in
`profiles/Brewfile.<name>` and is opt-in:

| Profile | Contents |
|---|---|
| `msp` | PowerShell 7, Azure CLI, Windows App, Royal TSX, dig/whois |
| `network` | Wireshark/tshark, nmap, mtr, iperf3, net-snmp, arp-scan, socat, cloudflared |
| `security` | Semgrep, Checkov, Syft, Grype, Cosign, OSV-Scanner, SOPS, age, step |
| `sysadmin` | tmux, btop, htop, ncdu, duf, rsync, rclone, mosh |
| `observability` | Grafana Alloy, Prometheus/promtool, k6, grpcurl, oha, logcli |
| `backup` | restic, kopia, rclone, age |
| `lab` | UTM, Lima |
| `work` | Employer-specific tooling (Azure DevOps, Atlassian, Salesforce, New Relic, mssql) |
| `optional` | act, Go, Android Studio, Vorssaint |

Packet capture and port scanning (`network`) may be restricted on employer
laptops; check policy before installing. After `msp`, install the Microsoft 365
modules with `pwsh ./powershell/install-modules.ps1 -Profile Core`.
RSAT / Active Directory / Group Policy tools need a Windows VM or admin host.

## Installation choices

```bash
# Link config only; no package installation
./install.sh

# Preview changes without modifying the machine
./install.sh --dry-run
./scripts/bootstrap.sh --dry-run

# Install only the core workstation
./scripts/bootstrap.sh

# Also install optional infrastructure/platform tools
./scripts/bootstrap.sh --with optional

# Also install work-laptop tooling (Azure, Atlassian, Salesforce, mssql, ...)
./scripts/bootstrap.sh --with work

# Engineering profiles (comma-separated, or 'all')
./scripts/bootstrap.sh --with msp,security,sysadmin

# Re-link only, without invoking Homebrew
./scripts/bootstrap.sh --skip-brew

# Inspect the machine
./scripts/doctor.sh

# Update declared Homebrew packages (does not uninstall unrelated packages)
./scripts/update.sh
./scripts/update.sh --with msp,security

# Validate repository files locally
./scripts/validate.sh
```

`make bootstrap`, `make install`, `make doctor`, `make update`, and `make
validate` are shortcuts for the corresponding scripts.

## Repository layout

```text
dotfiles/
├── .github/
│   ├── dependabot.yml
│   └── workflows/validate.yml
├── gh/config.yml
├── git/
│   ├── .gitconfig
│   ├── .gitconfig.local.example
│   └── ignore
├── macos/defaults.sh
├── scripts/
│   ├── bootstrap.sh
│   ├── doctor.sh
│   ├── update.sh
│   └── validate.sh
├── starship/starship.toml
├── templates/project/
│   ├── .editorconfig
│   ├── .gitattributes
│   ├── .gitignore
│   └── .vscode/extensions.json
├── vscode/settings.json
├── zsh/
│   ├── .zshenv
│   ├── .zprofile
│   ├── .zshrc
│   ├── .zshrc.local.example
│   ├── aliases.zsh
│   └── functions.zsh
├── Brewfile
├── profiles/Brewfile.<name>
├── powershell/install-modules.ps1
├── .npmrc.example
├── ssh/config.example
├── Brewfile.local.example
├── install.sh
├── apply-to-existing.sh
├── .editorconfig
├── .gitignore
└── Makefile
```

## Machine-local configuration

The installer creates the two shell/Git files from commented templates if they
do not already exist. Existing files are preserved. The other files are managed
separately as shown below.

| Local file | Purpose | Setup |
|---|---|---|
| `~/.gitconfig.local` | Email, macOS Keychain helper, FSMonitor and optional SSH signing | Created by installer if missing |
| `~/.zshrc.local` | Private paths, work-only environment and shell customizations | Created by installer if missing |
| `~/Brewfile.local` | Additional packages for one machine | Optional: copy `Brewfile.local.example` |
| `~/.config/gh/hosts.yml` | GitHub CLI authentication | Managed by `gh auth login` |

The installer backs up existing destinations before replacing them with
symlinks. It is safe to run again; already-correct symlinks are left alone.
Existing local-file contents are preserved, and regular local config files are
restricted to owner-only permissions (`600`).

**Important:** do not run `git config --global user.email ...` with this setup.
That would write into the tracked shared `.gitconfig`. Use the explicit
`--file ~/.gitconfig.local` command instead.

## Runtime management

Homebrew installs the language managers and SDKs, but project runtimes should
be selected per repository:

- **Node.js:** use `fnm` with a repository `.node-version` or `.nvmrc`.
- **Python:** use `uv` with a repository `.python-version` and `uv sync`.
- **.NET:** use the installed SDK; pin SDK selection in each repository with
  `global.json` when the project requires a specific version.
- **Frontend dependencies:** prefer the project's lockfile and package manager.

This keeps a university, personal, and work project from silently sharing an
incompatible runtime version.

## Git LFS

Git LFS is installed as a command-line tool. In a repository that actually uses
LFS, initialize it locally from that repository and fetch its objects:

```bash
git lfs install --local
git lfs pull
```

Use `--local` deliberately: a global `git lfs install` writes into the shared
`~/.gitconfig` symlink, which this repository manages as tracked configuration.

## Docker and local services

Docker Desktop is installed as an application, but it is not started or
configured automatically. Launch it once, complete first-run setup, then use
project-owned Compose files. The `dcu`, `dcd`, `dcl`, and `dcp` shell aliases
are shortcuts for Docker Compose commands.

## Optional macOS preferences

`macos/defaults.sh` is opt-in. It shows a preview by default. Run it with
`--apply` only after reviewing it; it enables Finder path/status bars and
visible file extensions.

## Security and maintenance

- Never commit `~/.gitconfig.local`, `~/.zshrc.local`, tokens, private keys or
  real `.env` files.
- `gitleaks` is available for scanning repositories for accidentally committed
  secrets.
- `user.useConfigOnly` prevents Git from guessing a commit email.
- `git pushf` uses `--force-with-lease`; still inspect the target branch first.
- `rebase.updateRefs` can move other local branches that point into a rewritten
  commit range. This is useful for stacked branches, but review branch pointers
  before rebasing shared local work.
- `rebase.autoStash` restores your dirty changes after a rebase; that restoration
  can itself conflict and may need manual resolution.
- `gbgd` asks before deleting local branches with missing upstreams.
- `gwip` runs normal commit hooks and signing; it does not bypass safeguards.
- `scripts/update.sh` updates declared packages but does not run
  `brew bundle cleanup`, which could uninstall packages not listed here.

## Compatibility notes

This repository targets macOS and Zsh. The configuration linker can run on
other Unix-like systems, but the Homebrew bootstrap and macOS preferences are
macOS-specific. Docker Desktop currently requires macOS 14 or newer; check the
current [Docker Desktop requirements](https://docs.docker.com/desktop/setup/install/mac-install/)
before bootstrapping an older Mac. The optional `vorssaint` cask is currently
Apple Silicon only, so it is intentionally excluded from the core Brewfile.
