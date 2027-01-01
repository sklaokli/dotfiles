#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)"
BACKUP_SUFFIX=".bak.$(date +%Y%m%d%H%M%S)"
PROFILE="full"
INSTALL_PACKAGES=0

usage() {
    cat <<'EOF'
Usage: ./install.sh [--minimal | --full] [--packages] [-h|--help]

Profiles:
  --minimal    CLI-only dotfiles (Bash, Git, SSH, Neovim, tmux) and minimal apt list
  --full       All dotfiles: CLI + desktop (Ghostty, fonts, XDG, Firefox) [default]

Options:
  --packages   Install apt packages for the selected profile before linking dotfiles
  -h, --help   Show this help message
EOF
}

while (($# > 0)); do
    case "$1" in
    --minimal)
        PROFILE="minimal"
        ;;
    --full)
        PROFILE="full"
        ;;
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

read_pkg_file() {
    local pkg_file="$1"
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
}

install_packages() {
    local -a pkgs=()

    read_pkg_file "$DOTFILES_DIR/config/apt/minimal.txt"
    if [[ "$PROFILE" == "full" ]]; then
        read_pkg_file "$DOTFILES_DIR/config/apt/desktop.txt"
    fi

    if ((${#pkgs[@]} == 0)); then
        printf 'No packages listed for profile: %s\n' "$PROFILE"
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
        printf 'No installable packages found for profile: %s\n' "$PROFILE"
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

link_firefox_user_js() {
    local src="$DOTFILES_DIR/config/firefox/user.js"
    local base ini rel_path profile_dir
    local linked=0

    for base in \
        "$HOME/snap/firefox/common/.mozilla/firefox" \
        "$HOME/.mozilla/firefox"; do
        ini="$base/profiles.ini"
        [[ -f "$ini" ]] || continue

        rel_path="$(
            awk -F= '
                /^\[Profile/ { in_profile=1; path=""; is_def=0; next }
                /^\[/        { if (in_profile && is_def && path != "") { print path; exit } in_profile=0 }
                in_profile && $1 == "Path"    { path=$2 }
                in_profile && $1 == "Default" && $2 == "1" { is_def=1 }
                END { if (in_profile && is_def && path != "") print path }
            ' "$ini"
        )"

        if [[ -z "$rel_path" ]]; then
            rel_path="$(
                awk -F= '
                    /^\[Install/ { in_inst=1; next }
                    /^\[/        { in_inst=0 }
                    in_inst && $1 == "Default" { print $2; exit }
                ' "$ini"
            )"
        fi

        [[ -n "$rel_path" ]] || continue
        profile_dir="$base/$rel_path"
        [[ -d "$profile_dir" ]] || continue

        link_file "$src" "$profile_dir/user.js"
        linked=1
    done

    if ((!linked)); then
        printf 'skip    firefox user.js (no Firefox profile found)\n'
    fi
}

if ((INSTALL_PACKAGES)); then
    install_packages
fi

# --- Minimal (CLI) dotfiles ---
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
link_file "$DOTFILES_DIR/config/nvim/init.lua" "$HOME/.config/nvim/init.lua"
link_file "$DOTFILES_DIR/config/nvim/lua" "$HOME/.config/nvim/lua"
link_file "$DOTFILES_DIR/config/tmux/tmux.conf" "$HOME/.config/tmux/tmux.conf"

# --- Full (Desktop) dotfiles ---
if [[ "$PROFILE" == "full" ]]; then
    link_file "$DOTFILES_DIR/config/fontconfig/65-thai.conf" "$HOME/.config/fontconfig/conf.d/65-thai.conf"
    link_file "$DOTFILES_DIR/config/ghostty/config" "$HOME/.config/ghostty/config"
    link_file "$DOTFILES_DIR/config/xdg/xdg-terminals.list" "$HOME/.config/xdg/xdg-terminals.list"
    link_firefox_user_js
fi
