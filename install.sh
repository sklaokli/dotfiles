#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)"
BACKUP_SUFFIX=".bak.$(date +%Y%m%d%H%M%S)"
INSTALL_PACKAGES=0

usage() {
    cat <<'EOF'
Usage: ./install.sh [--packages] [-h|--help]

Options:
  --packages   Install apt packages from config/apt/packages.txt before linking dotfiles
  -h, --help   Show this help message
EOF
}

while (($# > 0)); do
    case "$1" in
    --packages)
        INSTALL_PACKAGES=1
        ;;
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
    shift
done

install_packages() {
    local pkg_file="$DOTFILES_DIR/config/apt/packages.txt"
    local -a pkgs=()
    local line

    if [[ ! -f "$pkg_file" ]]; then
        printf 'Package list not found: %s\n' "$pkg_file" >&2
        exit 1
    fi

    while IFS= read -r line || [[ -n "$line" ]]; do
        line="${line%%#*}"
        line="${line#"${line%%[![:space:]]*}"}"
        line="${line%"${line##*[![:space:]]}"}"
        [[ -n "$line" ]] && pkgs+=("$line")
    done <"$pkg_file"

    if ((${#pkgs[@]} == 0)); then
        printf 'No packages listed in %s\n' "$pkg_file"
        return 0
    fi

    local -a apt_cmd=(apt-get)
    if ((EUID != 0)); then
        apt_cmd=(sudo apt-get)
    fi

    "${apt_cmd[@]}" update

    local -a available_pkgs=()
    local pkg candidate
    for pkg in "${pkgs[@]}"; do
        candidate="$(apt-cache policy "$pkg" 2>/dev/null | awk '/Candidate:/ {print $2}')"
        if [[ -n "$candidate" && "$candidate" != "(none)" ]]; then
            available_pkgs+=("$pkg")
        else
            printf 'skip    %s (not available in apt)\n' "$pkg"
        fi
    done

    if ((${#available_pkgs[@]} == 0)); then
        printf 'No installable packages found in %s\n' "$pkg_file"
        return 0
    fi

    "${apt_cmd[@]}" install -y "${available_pkgs[@]}"
}

link_file() {
    local src="$1"
    local dst="$2"

    mkdir -p "$(dirname -- "$dst")"

    if [[ -L "$dst" && "$(readlink -- "$dst")" == "$src" ]]; then
        printf 'ok      %s\n' "$dst"
        return 0
    fi

    if [[ -e "$dst" || -L "$dst" ]]; then
        if [[ -f "$dst" && ! -L "$dst" ]] && cmp -s -- "$src" "$dst"; then
            rm -- "$dst"
        else
            mv -- "$dst" "${dst}${BACKUP_SUFFIX}"
            printf 'backup  %s -> %s\n' "$dst" "${dst}${BACKUP_SUFFIX}"
        fi
    fi

    ln -s -- "$src" "$dst"
    printf 'link    %s -> %s\n' "$dst" "$src"
}

if ((INSTALL_PACKAGES)); then
    install_packages
fi

link_file "$DOTFILES_DIR/config/bash/.bashrc" "$HOME/.bashrc"
link_file "$DOTFILES_DIR/config/bash/.bash_aliases" "$HOME/.bash_aliases"
link_file "$DOTFILES_DIR/config/bash/.profile" "$HOME/.profile"
link_file "$DOTFILES_DIR/config/git/.gitconfig" "$HOME/.gitconfig"
link_file "$DOTFILES_DIR/config/git/ignore" "$HOME/.config/git/ignore"
mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"
if [[ "$(stat -c '%a' "$DOTFILES_DIR/config/ssh/config" 2>/dev/null || true)" != "600" ]] && [[ -w "$DOTFILES_DIR/config/ssh/config" ]]; then
    chmod 600 "$DOTFILES_DIR/config/ssh/config"
fi
link_file "$DOTFILES_DIR/config/ssh/config" "$HOME/.ssh/config"
link_file "$DOTFILES_DIR/config/fontconfig/65-thai.conf" "$HOME/.config/fontconfig/conf.d/65-thai.conf"
link_file "$DOTFILES_DIR/config/ghostty/config" "$HOME/.config/ghostty/config"
link_file "$DOTFILES_DIR/config/nvim/init.lua" "$HOME/.config/nvim/init.lua"
link_file "$DOTFILES_DIR/config/nvim/lua" "$HOME/.config/nvim/lua"
link_file "$DOTFILES_DIR/config/tmux/tmux.conf" "$HOME/.config/tmux/tmux.conf"
link_file "$DOTFILES_DIR/config/tmux/popup.sh" "$HOME/.config/tmux/popup.sh"
link_file "$DOTFILES_DIR/config/xdg/xdg-terminals.list" "$HOME/.config/xdg-terminals.list"
