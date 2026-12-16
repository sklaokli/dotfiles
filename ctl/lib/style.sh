#!/usr/bin/env bash
# Shared SysV / OpenRC boot-style output helpers for ctl subcommands.

CTL_COLOR_ENABLED=0
if [[ -z "${NO_COLOR+x}" ]]; then
    if [[ -n "${CLICOLOR_FORCE:-}" && "${CLICOLOR_FORCE}" != "0" ]]; then
        CTL_COLOR_ENABLED=1
    elif [[ -t 1 && -n "${TERM:-}" && "${TERM}" != "dumb" ]]; then
        CTL_COLOR_ENABLED=1
    fi
fi

C_RESET=""
C_BOLD=""
C_DIM=""
C_CYAN=""
C_GREEN=""
C_YELLOW=""
C_RED=""
if (( CTL_COLOR_ENABLED )); then
    C_RESET=$'\033[0m'
    C_BOLD=$'\033[1m'
    C_DIM=$'\033[2m'
    C_CYAN=$'\033[1;36m'
    C_GREEN=$'\033[1;32m'
    C_YELLOW=$'\033[1;33m'
    C_RED=$'\033[1;31m'
fi

CTL_TERM_WIDTH=78
if [[ -t 1 ]] && command -v tput >/dev/null 2>&1; then
    _ctl_cols="$(tput cols 2>/dev/null || printf '78')"
    if (( _ctl_cols >= 60 && _ctl_cols < 78 )); then
        CTL_TERM_WIDTH="$_ctl_cols"
    fi
fi
CTL_LABEL_COL=$(( CTL_TERM_WIDTH - 11 ))

# shellcheck disable=SC2034
ok_count=0
# shellcheck disable=SC2034
warn_count=0
# shellcheck disable=SC2034
fail_count=0
# shellcheck disable=SC2034
skip_count=0

_ctl_header_printed=0

_ctl_finish() {
    if (( _ctl_header_printed )); then
        printf '\n'
    fi
}
trap _ctl_finish EXIT

print_header() {
    local title="$1"
    local subtitle="${2:-}"
    _ctl_header_printed=1
    if [[ -n "$subtitle" ]]; then
        printf '\n%s*%s %s%s%s — %s\n' "$C_CYAN" "$C_RESET" "$C_BOLD" "$title" "$C_RESET" "$subtitle"
    else
        printf '\n%s*%s %s%s%s\n' "$C_CYAN" "$C_RESET" "$C_BOLD" "$title" "$C_RESET"
    fi
}

print_section() {
    printf '\n%s*%s %s%s%s\n' "$C_GREEN" "$C_RESET" "$C_BOLD" "$1" "$C_RESET"
}

print_row() {
    local msg="$1"
    local kind="$2"
    local msg_len="${#msg}"
    local dot_count=$(( CTL_LABEL_COL - msg_len ))
    local dots=""

    if (( dot_count < 3 )); then
        dot_count=3
    fi
    printf -v dots '%*s' "$dot_count" ''
    dots="${dots// /.}"

    local badge=""
    case "$kind" in
        ok)
            badge="[  ${C_GREEN}OK${C_RESET}  ]"
            (( ok_count += 1 ))
            ;;
        warn)
            badge="[ ${C_YELLOW}WARN${C_RESET} ]"
            (( warn_count += 1 ))
            ;;
        fail)
            badge="[${C_RED}FAILED${C_RESET}]"
            (( fail_count += 1 ))
            ;;
        info)
            badge="[ ${C_CYAN}INFO${C_RESET} ]"
            ;;
        skip)
            badge="[ ${C_DIM}SKIP${C_RESET} ]"
            (( skip_count += 1 ))
            ;;
    esac

    printf '  %s %s%s%s %s\n' "$msg" "$C_DIM" "$dots" "$C_RESET" "$badge"
}

print_indented() {
    local line
    while IFS= read -r line; do
        printf '    %s\n' "$line"
    done <<< "$1"
}
