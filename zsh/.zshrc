# Interactive zsh configuration.
[[ -o interactive ]] || return

setopt AUTO_CD
setopt INTERACTIVE_COMMENTS
setopt APPEND_HISTORY
setopt INC_APPEND_HISTORY
setopt SHARE_HISTORY
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_SAVE_NO_DUPS
setopt HIST_REDUCE_BLANKS
setopt EXTENDED_HISTORY

HISTFILE="$HOME/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000

# Use emacs-style key bindings.
bindkey -e

# Completion system and cache.
if [[ -d "$HOME/.docker/completions" ]]; then
    fpath=("$HOME/.docker/completions" $fpath)
fi
mkdir -p "$XDG_CACHE_HOME/zsh"
autoload -Uz compinit
compinit -d "$XDG_CACHE_HOME/zsh/zcompdump-${ZSH_VERSION}"
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'

# User package-manager paths.
export PNPM_HOME="${PNPM_HOME:-$HOME/Library/pnpm}"
[[ -d "$PNPM_HOME" ]] && path=("$PNPM_HOME" $path)
export BUN_INSTALL="${BUN_INSTALL:-$HOME/.bun}"
[[ -d "$BUN_INSTALL/bin" ]] && path=("$BUN_INSTALL/bin" $path)

# Node.js: fnm reads project .node-version / .nvmrc files when changing dirs.
if (( $+commands[fnm] )); then
    eval "$(fnm env --use-on-cd --shell zsh)"
fi

# Environment-per-project support.
if (( $+commands[direnv] )); then
    eval "$(direnv hook zsh)"
fi

# Fuzzy finder key bindings and completion.
if (( $+commands[fzf] )); then
    source <(fzf --zsh)
fi

# Fast directory jumping.
if (( $+commands[zoxide] )); then
    eval "$(zoxide init zsh)"
fi

# Personal aliases and functions live in tracked files.
DOTFILES_ZSH_DIR="${${(%):-%N}:A:h}"
source "$DOTFILES_ZSH_DIR/aliases.zsh"
source "$DOTFILES_ZSH_DIR/functions.zsh"
unset DOTFILES_ZSH_DIR

# Per-machine additions: work paths, private environment variables, etc.
[[ -f "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"

# Keep Starship last so it owns the prompt.
if (( $+commands[starship] )); then
    eval "$(starship init zsh)"
fi
