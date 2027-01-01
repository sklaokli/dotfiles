#!/usr/bin/env bash
# Optional non-apt desktop apps & GNOME extensions installer
# Usage: ./config/apps/install.sh
set -euo pipefail

usage() {
    cat <<'EOF'
Usage: ./config/apps/install.sh [-h|--help]

Idempotently installs third-party desktop apps & GNOME extensions not in apt:
  - VS Code (official Microsoft .deb, sets up apt repo)
  - LocalSend (official Snap)
  - Obsidian (official Snap, --classic)
  - GNOME extensions: Clipboard Indicator, Caffeine, Blur My Shell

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

run_sudo() {
    if ((EUID == 0)); then
        "$@"
    else
        sudo "$@"
    fi
}

install_vscode() {
    if command -v code >/dev/null 2>&1; then
        printf 'ok      vscode\n'
        return 0
    fi

    if ! command -v curl >/dev/null 2>&1 || ! command -v apt-get >/dev/null 2>&1; then
        printf 'skip    vscode (curl or apt-get not available)\n'
        return 0
    fi

    local tmp_deb
    tmp_deb="$(mktemp --suffix=.deb)"
    printf 'install vscode\n'
    curl -fsSL "https://code.visualstudio.com/sha/download?build=stable&os=linux-deb-x64" -o "$tmp_deb"
    run_sudo apt-get install -y "$tmp_deb"
    rm -f "$tmp_deb"
}

install_snap_pkg() {
    local name="$1"
    shift

    if ! command -v snap >/dev/null 2>&1; then
        printf 'skip    %s (snap not installed)\n' "$name"
        return 0
    fi

    if snap list "$name" >/dev/null 2>&1; then
        printf 'ok      %s (snap)\n' "$name"
        return 0
    fi

    printf 'install %s (snap)\n' "$name"
    run_sudo snap install "$name" "$@"
}

install_gnome_extension() {
    local uuid="$1"
    local ext_dir="$HOME/.local/share/gnome-shell/extensions/$uuid"

    if ! command -v gnome-shell >/dev/null 2>&1 || ! command -v gnome-extensions >/dev/null 2>&1; then
        printf 'skip    %s (GNOME Shell not installed)\n' "$uuid"
        return 0
    fi

    if [[ -d "$ext_dir" ]]; then
        printf 'ok      %s\n' "$uuid"
        return 0
    fi

    if ! command -v curl >/dev/null 2>&1 || ! command -v jq >/dev/null 2>&1; then
        printf 'skip    %s (curl or jq not available)\n' "$uuid"
        return 0
    fi

    local shell_ver dl_path tmp_zip
    shell_ver="$(gnome-shell --version | awk '{print $3}' | cut -d. -f1)"
    dl_path="$(
        curl -fsSL "https://extensions.gnome.org/extension-info/?uuid=${uuid}&shell_version=${shell_ver}" |
            jq -r '.download_url // empty'
    )"

    if [[ -z "$dl_path" ]]; then
        printf 'skip    %s (no build found for GNOME Shell %s)\n' "$uuid" "$shell_ver"
        return 0
    fi

    tmp_zip="$(mktemp --suffix=.zip)"
    printf 'install %s\n' "$uuid"
    curl -fsSL "https://extensions.gnome.org${dl_path}" -o "$tmp_zip"
    gnome-extensions install --force "$tmp_zip"
    rm -f "$tmp_zip"

    # Enable if already discovered; otherwise register in enabled-extensions for next login
    if ! gnome-extensions enable "$uuid" >/dev/null 2>&1 && command -v gsettings >/dev/null 2>&1; then
        local current
        current="$(gsettings get org.gnome.shell enabled-extensions)"
        if [[ "$current" != *"'$uuid'"* ]]; then
            if [[ "$current" == "@as []" || "$current" == "[]" ]]; then
                gsettings set org.gnome.shell enabled-extensions "['$uuid']"
            else
                gsettings set org.gnome.shell enabled-extensions "${current%]}, '$uuid']"
            fi
        fi
    fi
}

install_vscode
install_snap_pkg localsend
install_snap_pkg obsidian --classic
install_gnome_extension "clipboard-indicator@tudmotu.com"
install_gnome_extension "caffeine@patapon.info"
install_gnome_extension "blur-my-shell@aunetx"
