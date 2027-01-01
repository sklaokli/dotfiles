#!/usr/bin/env bash
# Keyboard-only GNOME desktop & workspace setup (Sway/i3-style Super layer)
# Usage: ./config/gnome/setup.sh [--reset]
set -euo pipefail

usage() {
    cat <<'EOF'
Usage: ./config/gnome/setup.sh [--reset] [-h|--help]

Applies keyboard-only GNOME workspace shortcuts and minimal desktop polish:
  Workspaces & keys:
    Super+1..5        Switch to workspace 1..5
    Super+Shift+1..5  Move window to workspace 1..5
    Super+Return      Launch default terminal (Ghostty)
    Super+q           Close window
    Super+f           Toggle fullscreen
    Super+m           Toggle maximize
    Alt+Shift         Toggle English (US) / Thai (Kedmanee) keyboard layout
  Desktop polish:
    - Per-window keyboard language memory (English US + Thai Kedmanee)
    - Disable Ubuntu Dock and Desktop Icons (Super still opens native overview)
    - Disable animations (including tiling) for instant window/workspace switching
    - Dark mode, 24h clock with weekday, battery %, JetBrains Mono monospace, 6px tiling gaps

Options:
  --reset             Restore Ubuntu/GNOME default values
  -h, --help          Show this help message
EOF
}

RESET=0
while (($# > 0)); do
    case "$1" in
    --reset) RESET=1 ;;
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

if ! command -v gsettings >/dev/null 2>&1; then
    printf 'gsettings not found (GNOME not installed).\n' >&2
    exit 1
fi

has_schema() {
    gsettings list-schemas 2>/dev/null | grep -qx "$1"
}

toggle_ext() {
    local action="$1"
    local ext="$2"
    if command -v gnome-extensions >/dev/null 2>&1 && gnome-extensions list 2>/dev/null | grep -qx "$ext"; then
        gnome-extensions "$action" "$ext"
    fi
}

if ((RESET)); then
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

    gsettings reset org.gnome.desktop.input-sources sources
    gsettings reset org.gnome.desktop.input-sources xkb-options
    gsettings reset org.gnome.desktop.input-sources per-window

    gsettings reset org.gnome.desktop.interface enable-animations
    gsettings reset org.gnome.desktop.interface clock-show-weekday
    gsettings reset org.gnome.desktop.interface show-battery-percentage
    gsettings reset org.gnome.desktop.interface monospace-font-name
    gsettings reset org.gnome.desktop.background primary-color
    if has_schema org.gnome.shell.extensions.tiling-assistant; then
        gsettings reset org.gnome.shell.extensions.tiling-assistant enable-tile-animations
        gsettings reset org.gnome.shell.extensions.tiling-assistant enable-untile-animations
        gsettings reset org.gnome.shell.extensions.tiling-assistant window-gap
        gsettings reset org.gnome.shell.extensions.tiling-assistant screen-top-gap
        gsettings reset org.gnome.shell.extensions.tiling-assistant screen-bottom-gap
        gsettings reset org.gnome.shell.extensions.tiling-assistant screen-left-gap
        gsettings reset org.gnome.shell.extensions.tiling-assistant screen-right-gap
    fi
    toggle_ext enable ubuntu-dock@ubuntu.com
    toggle_ext enable ding@rastersoft.com
    printf 'Reset GNOME desktop and keybindings to defaults.\n'
    exit 0
fi

# --- Fixed 5 workspaces (1=terminal, 2=browser, 3..5=misc) ---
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

# --- Window & terminal shortcuts (preserving stock fallbacks) ---
gsettings set org.gnome.desktop.wm.keybindings close "['<Super>q', '<Alt>F4']"
gsettings set org.gnome.desktop.wm.keybindings toggle-fullscreen "['<Super>f']"
gsettings set org.gnome.desktop.wm.keybindings toggle-maximized "['<Super>m', '<Alt>F10']"
gsettings set org.gnome.settings-daemon.plugins.media-keys terminal "['<Super>Return', '<Primary><Alt>t']"

# --- Input sources (English US + Thai Kedmanee, Alt+Shift toggle, per-window) ---
gsettings set org.gnome.desktop.input-sources sources "[('xkb', 'us'), ('xkb', 'th')]"
gsettings set org.gnome.desktop.input-sources xkb-options "['grp:alt_shift_toggle']"
gsettings set org.gnome.desktop.input-sources per-window true

# --- Minimal desktop polish ---
toggle_ext disable ubuntu-dock@ubuntu.com
toggle_ext disable ding@rastersoft.com
gsettings set org.gnome.desktop.interface enable-animations false
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
gsettings set org.gnome.desktop.interface clock-format '24h'
gsettings set org.gnome.desktop.interface clock-show-weekday true
gsettings set org.gnome.desktop.interface show-battery-percentage true
gsettings set org.gnome.desktop.interface monospace-font-name 'JetBrains Mono 11'
gsettings set org.gnome.desktop.background primary-color '#1e1e2e'

# --- Instant tiling with subtle 6px gaps (Ubuntu Tiling Assistant) ---
if has_schema org.gnome.shell.extensions.tiling-assistant; then
    gsettings set org.gnome.shell.extensions.tiling-assistant enable-tile-animations false
    gsettings set org.gnome.shell.extensions.tiling-assistant enable-untile-animations false
    gsettings set org.gnome.shell.extensions.tiling-assistant window-gap 6
    gsettings set org.gnome.shell.extensions.tiling-assistant screen-top-gap 6
    gsettings set org.gnome.shell.extensions.tiling-assistant screen-bottom-gap 6
    gsettings set org.gnome.shell.extensions.tiling-assistant screen-left-gap 6
    gsettings set org.gnome.shell.extensions.tiling-assistant screen-right-gap 6
fi

printf 'Applied GNOME shortcuts and minimal desktop settings.\n'
