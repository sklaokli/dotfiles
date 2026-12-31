#!/usr/bin/env bash
# Helper commands for tmux display-popup bindings (~/.config/tmux/popup.sh)
set -euo pipefail

WORKSPACE_DIR="${WORKSPACE_DIR:-$HOME/Workspace}"

copy_text() {
    local text="$1"
    printf '%s' "$text" | tmux load-buffer -
    if [[ -n "${WAYLAND_DISPLAY:-}" ]] && command -v wl-copy >/dev/null 2>&1; then
        printf '%s' "$text" | wl-copy
    elif [[ -n "${DISPLAY:-}" ]] && command -v xclip >/dev/null 2>&1; then
        printf '%s' "$text" | xclip -selection clipboard -in
    fi
}

cmd_project() {
    local dir name
    dir=$(
        for d in "$WORKSPACE_DIR"/src/*/ "$WORKSPACE_DIR/notes" "$WORKSPACE_DIR/scratch"; do
            [[ -d "$d" ]] || continue
            d="${d%/}"
            printf '%s\t%s\n' "$d" "${d##*/}"
        done | fzf --reverse --delimiter=$'\t' --with-nth=2 --prompt="Project ❯ " | cut -f1 || true
    )
    [[ -n "$dir" ]] || return 0
    name="$(basename -- "$dir" | tr '.: ' '---')"
    if [[ -n "${TMUX:-}" ]]; then
        if ! tmux has-session -t "=$name" 2>/dev/null; then
            tmux new-session -ds "$name" -c "$dir"
        fi
        tmux switch-client -t "=$name"
    else
        exec tmux new-session -As "$name" -c "$dir"
    fi
}

cmd_git() {
    if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        local repo
        repo=$(
            for d in "$WORKSPACE_DIR"/src/*/; do
                [[ -d "$d/.git" || -f "$d/.git" ]] || continue
                d="${d%/}"
                printf '%s\t%s\n' "$d" "${d##*/}"
            done | fzf --reverse --delimiter=$'\t' --with-nth=2 --prompt="Repo ❯ " --header="Not in a git repo — pick one" | cut -f1 || true
        )
        [[ -n "$repo" ]] || return 0
        cd "$repo"
    fi

    git log --color=always --oneline --decorate -n 200 |
        fzf --ansi --reverse --no-sort \
            --prompt="Git ($(basename -- "$(git rev-parse --show-toplevel)")) ❯ " \
            --header='Enter: full diff · Ctrl-y: copy SHA' \
            --preview-window='right:60%,<90(down:55%)' \
            --preview='git show --color=always --stat --patch {1} | head -n 200' \
            --bind 'enter:execute(git show --color=always {1} | less -iRX)' \
            --bind "ctrl-y:execute-silent($0 _copy {1})+abort" || true
}

case "${1:-}" in
project) cmd_project ;;
git) cmd_git ;;
_copy) copy_text "${2:-}" ;;
*)
    printf 'Usage: %s {project|git}\n' "$0" >&2
    exit 2
    ;;
esac
