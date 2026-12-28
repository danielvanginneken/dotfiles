# Login-shell setup.

# Homebrew: support both Apple Silicon and Intel Macs.
if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
fi

# PostgreSQL client tools (libpq is keg-only in Homebrew).
if command -v brew >/dev/null 2>&1; then
    LIBPQ_PREFIX="$(brew --prefix libpq 2>/dev/null || true)"
    if [[ -n "$LIBPQ_PREFIX" && -d "$LIBPQ_PREFIX/bin" ]]; then
        path=("$LIBPQ_PREFIX/bin" $path)
    fi
fi

# Docker Desktop's user-scoped CLI tools.
[[ -d "$HOME/.docker/bin" ]] && path=("$HOME/.docker/bin" $path)
