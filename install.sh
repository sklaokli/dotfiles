#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)"
BACKUP_SUFFIX=".bak.$(date +%Y%m%d%H%M%S)"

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

link_file "$DOTFILES_DIR/bash/.bashrc" "$HOME/.bashrc"
link_file "$DOTFILES_DIR/bash/.bash_aliases" "$HOME/.bash_aliases"
link_file "$DOTFILES_DIR/bash/.profile" "$HOME/.profile"
link_file "$DOTFILES_DIR/git/.gitconfig" "$HOME/.gitconfig"
link_file "$DOTFILES_DIR/git/ignore" "$HOME/.config/git/ignore"
link_file "$DOTFILES_DIR/doc/packages.txt" "$HOME/doc/packages.txt"

for script in "$DOTFILES_DIR"/bin/*; do
    [[ -f "$script" ]] || continue
    link_file "$script" "$HOME/bin/$(basename -- "$script")"
done
