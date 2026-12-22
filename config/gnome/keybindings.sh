#!/usr/bin/env bash
# Keyboard-only GNOME workspace & window shortcuts (Sway/i3-style Super layer)
# Usage: ./config/gnome/keybindings.sh [--reset]
set -euo pipefail

usage() {
    cat <<'EOF'
Usage: ./config/gnome/keybindings.sh [--reset] [-h|--help]

Applies keyboard-only GNOME workspace and window shortcuts:
  Super+1..5        Switch to workspace 1..5
  Super+Shift+1..5  Move window to workspace 1..5
  Super+Return      Launch default terminal (Ghostty)
  Super+q           Close window
  Super+f           Toggle fullscreen
  Super+m           Toggle maximize

Options:
  --reset           Restore Ubuntu/GNOME default values
  -h, --help        Show this help message
EOF
}

RESET=0
while (( $# > 0 )); do
    case "$1" in
        --reset) RESET=1 ;;
        -h|--help)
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

if ! command -v gsettings >/dev/null 2>&1; then
    printf 'gsettings not found (GNOME not installed).\n' >&2
    exit 1
fi

has_schema() {
    gsettings list-schemas 2>/dev/null | grep -qx "$1"
}

if (( RESET )); then
    gsettings reset org.gnome.mutter dynamic-workspaces
    gsettings reset org.gnome.desktop.wm.preferences num-workspaces
    if has_schema org.gnome.shell.extensions.dash-to-dock; then
        gsettings reset org.gnome.shell.extensions.dash-to-dock hot-keys
    fi
    for i in 1 2 3 4 5; do
        gsettings reset org.gnome.shell.keybindings "switch-to-application-$i"
        gsettings reset org.gnome.desktop.wm.keybindings "switch-to-workspace-$i"
        gsettings reset org.gnome.desktop.wm.keybindings "move-to-workspace-$i"
    done
    gsettings reset org.gnome.desktop.wm.keybindings close
    gsettings reset org.gnome.desktop.wm.keybindings toggle-fullscreen
    gsettings reset org.gnome.desktop.wm.keybindings toggle-maximized
    gsettings reset org.gnome.settings-daemon.plugins.media-keys terminal
    printf 'Reset GNOME keybindings to defaults.\n'
    exit 0
fi

# Fixed 5 workspaces (1=terminal, 2=browser, 3..5=misc)
gsettings set org.gnome.mutter dynamic-workspaces false
gsettings set org.gnome.desktop.wm.preferences num-workspaces 5

# Free Super+1..5 from Ubuntu Dock app launching
if has_schema org.gnome.shell.extensions.dash-to-dock; then
    gsettings set org.gnome.shell.extensions.dash-to-dock hot-keys false
fi

for i in 1 2 3 4 5; do
    gsettings set org.gnome.shell.keybindings "switch-to-application-$i" "[]"
    gsettings set org.gnome.desktop.wm.keybindings "switch-to-workspace-$i" "['<Super>$i']"
    gsettings set org.gnome.desktop.wm.keybindings "move-to-workspace-$i" "['<Super><Shift>$i']"
done

# Window & terminal shortcuts (preserving stock fallbacks)
gsettings set org.gnome.desktop.wm.keybindings close "['<Super>q', '<Alt>F4']"
gsettings set org.gnome.desktop.wm.keybindings toggle-fullscreen "['<Super>f']"
gsettings set org.gnome.desktop.wm.keybindings toggle-maximized "['<Super>m', '<Alt>F10']"
gsettings set org.gnome.settings-daemon.plugins.media-keys terminal "['<Super>Return', '<Primary><Alt>t']"

printf 'Applied keyboard-only GNOME shortcuts (Super+1..5, Super+Shift+1..5, Super+Return/q/f/m).\n'
