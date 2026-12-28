# Create a directory and enter it.
mkcd() {
    if [[ -z "${1:-}" ]]; then
        print -u2 'usage: mkcd <directory>'
        return 2
    fi
    command mkdir -p -- "$1" && builtin cd -- "$1"
}

# Move to the root of the current Git repository.
croot() {
    local root
    root="$(git rev-parse --show-toplevel 2>/dev/null)" || {
        print -u2 'Not inside a Git repository.'
        return 1
    }
    builtin cd -- "$root"
}

# List listening TCP ports (macOS).
ports() {
    command lsof -nP -iTCP -sTCP:LISTEN
}

# Remove local branches whose upstream has disappeared, with confirmation.
gbgd() {
    local -a branches
    branches=("${(@f)$(git for-each-ref --format='%(refname:short) %(upstream:track)' refs/heads | awk '$2 == "[gone]" { print $1 }')}")

    if (( ${#branches[@]} == 0 )); then
        print 'No local branches with deleted upstreams.'
        return 0
    fi

    print 'Branches with deleted upstreams:'
    print -l -- "${branches[@]}"
    if ! read -q 'reply?Delete these branches with `git branch -d`? [y/N] '; then
        print
        return 1
    fi
    print
    git branch --delete -- "${branches[@]}"
}

# Create a normal WIP commit: hooks and signing are not bypassed.
gwip() {
    git add --all && git commit --message 'wip: checkpoint'
}

gunwip() {
    local subject
    subject="$(git log -1 --format=%s 2>/dev/null)" || return 1
    if [[ "$subject" != 'wip: checkpoint' ]]; then
        print -u2 'The latest commit is not the dotfiles WIP checkpoint.'
        return 1
    fi
    git reset --soft HEAD~1
}
