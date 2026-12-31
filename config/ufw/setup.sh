#!/usr/bin/env bash
# Baseline UFW firewall setup for personal Ubuntu / Debian workstation
# Usage: ./config/ufw/setup.sh
set -euo pipefail

usage() {
    cat <<'EOF'
Usage: ./config/ufw/setup.sh [-h|--help]

Applies idempotent baseline UFW firewall rules:
  - Default deny incoming, allow outgoing
  - Allow port 53317 (LocalSend)
  - Enable UFW and print active status

Options:
  -h, --help   Show this help message
EOF
}

if (($# > 0)); then
    case "$1" in
    -h | --help)
        usage
        exit 0
        ;;
    *)
        printf 'Unknown option: %s\n' "$1" >&2
        usage >&2
        exit 2
        ;;
    esac
fi

if ! command -v ufw >/dev/null 2>&1; then
    printf 'ufw not found. Install it first: sudo apt install ufw\n' >&2
    exit 1
fi

ufw_cmd=(ufw)
if ((EUID != 0)); then
    ufw_cmd=(sudo ufw)
fi

"${ufw_cmd[@]}" default deny incoming
"${ufw_cmd[@]}" default allow outgoing
"${ufw_cmd[@]}" allow 53317 comment 'LocalSend'
"${ufw_cmd[@]}" --force enable
"${ufw_cmd[@]}" status verbose
