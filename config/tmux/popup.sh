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

cmd_grep() {
    local search_dir="$PWD"
    local prompt="Grep ❯ "
    if [[ "$search_dir" == "$HOME" && -d "$WORKSPACE_DIR" ]]; then
        search_dir="$WORKSPACE_DIR"
        prompt="Grep ($(basename -- "$WORKSPACE_DIR")) ❯ "
    fi
    cd "$search_dir"

    local rg_cmd='rg --line-number --no-heading --color=always --smart-case --glob "!.git" --glob "!snap" -- {q} || true'

    local out key sel file rest line
    out=$(
        fzf --ansi --reverse --disabled \
            --delimiter=':' \
            --prompt="$prompt" \
            --expect='ctrl-y' \
            --header='Type to search · Enter: edit · Ctrl-y: copy file:line' \
            --bind "change:reload:$rg_cmd" \
            --preview-window='right:55%,<80(down:50%)' \
            --preview="$0 _preview {1} {2}" </dev/null || true
    )
    key="$(printf '%s\n' "$out" | sed -n '1p')"
    sel="$(printf '%s\n' "$out" | sed -n '2p')"
    [[ -n "$sel" ]] || return 0

    file="${sel%%:*}"
    rest="${sel#*:}"
    line="${rest%%:*}"
    if [[ "$key" == "ctrl-y" ]]; then
        copy_text "${file}:${line}"
    else
        "${EDITOR:-nvim}" "+$line" "$file"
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

render_status() {
    local bat="N/A" tmp="N/A" b z t
    for b in /sys/class/power_supply/BAT*; do
        if [[ -r "$b/capacity" ]]; then
            bat="$(<"$b/capacity")%"
            [[ -r "$b/status" ]] && bat+=" ($(<"$b/status"))"
            break
        fi
    done
    for z in /sys/class/thermal/thermal_zone*; do
        [[ -r "$z/type" && -r "$z/temp" ]] || continue
        case "$(<"$z/type")" in
            x86_pkg_temp|TCPU)
                t="$(<"$z/temp")"
                tmp="$((t / 1000))°C"
                break
                ;;
        esac
    done

    printf '\033[1;34m── System ──\033[0m\n'
    printf 'Host: %s  |  %s  |  Load: %s\n' \
        "$(hostname)" "$(uptime -p)" "$(awk '{print $1, $2, $3}' /proc/loadavg)"
    printf 'Battery: %s  |  CPU Temp: %s\n' "$bat" "$tmp"

    printf '\n\033[1;34m── Memory ──\033[0m\n'
    free -h

    printf '\n\033[1;34m── Disk ──\033[0m\n'
    df -h / /home 2>/dev/null | awk 'NR==1 || !seen[$1]++'

    printf '\n\033[1;34m── Network ──\033[0m\n'
    ip -br -4 addr show up 2>/dev/null | grep ' UP ' || printf 'offline\n'

    printf '\n\033[1;34m── Top Processes (CPU) ──\033[0m\n'
    ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 7

    printf '\n\033[2m[r] refresh · [q / Esc] close · auto-refresh every 5s\033[0m'
}

cmd_status() {
    local frame key=""
    trap 'printf "\033[?25h"' EXIT
    printf '\033[?25l\033[2J'
    while :; do
        frame="$(render_status)"
        printf '\033[H%s\033[J' "$frame"
        if read -rsn1 -t 5 key; then
            case "$key" in
                q|$'\e') break ;;
                r) continue ;;
            esac
        fi
    done
}

cmd_preview() {
    local file="${1:-}" line="${2:-}"
    [[ -n "$file" && -n "$line" && -r "$file" ]] || return 0
    [[ "$line" =~ ^[0-9]+$ ]] || return 0
    local start=$((line > 15 ? line - 15 : 1))
    local end=$((line + 35))
    awk -v s="$start" -v e="$end" -v n="$line" '
        NR >= s && NR <= e {
            if (NR == n) printf "\033[1;33m> %4d  %s\033[0m\n", NR, $0
            else printf "  %4d  %s\n", NR, $0
        }
    ' "$file"
}

case "${1:-}" in
    project)  cmd_project ;;
    grep)     cmd_grep ;;
    git)      cmd_git ;;
    status)   cmd_status ;;
    _preview) cmd_preview "${2:-}" "${3:-}" ;;
    _copy)    copy_text "${2:-}" ;;
    *)
        printf 'Usage: %s {project|grep|git|status}\n' "$0" >&2
        exit 2
        ;;
esac
