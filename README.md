# dotfiles

Personal Debian / Ubuntu dotfiles and curated package profiles (`--minimal` for CLI/servers, `--full` for desktop workstations).

## Scope

Keep this repo focused on **how you work**, not what you're currently working on:

- **Minimal (`--minimal`):** CLI configs (Bash, Git, SSH, Neovim, tmux) and baseline CLI packages in `config/apt/minimal.txt`. Ideal for servers, containers, and SSH boxes.
- **Full (`--full`, default):** Everything in `--minimal` plus desktop configs (Ghostty, Thai fonts, XDG terminal, Firefox `user.js`) and desktop `apt` packages in `config/apt/desktop.txt`.
- **Optional desktop setup:** Non-`apt` desktop apps (`make apps`) and system tweaks (`make keyd`, `make gnome`, `make ufw`).
- **Out of scope:** Project-specific language runtimes, heavy daemons (e.g. Docker), compiled binaries, and secrets or host-specific settings (use the untracked `*.local` overrides below).

## Quick start

Link dotfiles into `~` (no `sudo` required):

```bash
make install          # or ./install.sh --full (use --minimal for CLI-only)
```

Bootstrap packages + dotfiles:

```bash
make minimal          # CLI-only server / container (./install.sh --minimal --packages)
make full             # Full desktop workstation   (./install.sh --full --packages)
make apps             # Optional 3rd-party GUI apps & GNOME extensions (VS Code, LocalSend, Obsidian, Clipboard Indicator, Caffeine, Blur My Shell)
```

Run `make` (or `make help`) to list available targets (`install`, `minimal`, `full`, `apps`, `keyd`, `gnome`, `ufw`, `lint`, `fmt`, `test-docker`).

`install.sh` is idempotent: it creates symlinks into `~`, leaves matching symlinks untouched, and backs up any differing existing files (`*.bak.<timestamp>`) before replacing them.

## Layout

All managed configs and packages live under `config/`:

| Path in repo | Profile / Target | Notes |
| --- | --- | --- |
| `config/bash/.bashrc` | `minimal` → `~/.bashrc` | Interactive Bash settings (history, prompt, editor, pager, fzf, zoxide) |
| `config/bash/.bash_aliases` | `minimal` → `~/.bash_aliases` | Display-only defaults (`--color=auto`, `-h`, `fd`/`bat` aliases) |
| `config/bash/.profile` | `minimal` → `~/.profile` | Login shell (`~/.local/bin` on `PATH`, sources `~/.bashrc`) |
| `config/git/.gitconfig` | `minimal` → `~/.gitconfig` | Git identity & defaults (`main`, `histogram`, `zdiff3`, `rerere`) |
| `config/git/ignore` | `minimal` → `~/.config/git/ignore` | Global Git ignore patterns |
| `config/ssh/config` | `minimal` → `~/.ssh/config` | Non-secret SSH client config (GitHub + multiplexing) |
| `config/nvim/init.lua` | `minimal` → `~/.config/nvim/init.lua` | LazyVim entrypoint (+ optional `~/.config/nvim/local.lua`) |
| `config/nvim/lua/` | `minimal` → `~/.config/nvim/lua` | LazyVim config (Catppuccin Mocha transparent, Wayland/OSC 52 clipboard, Thai `langmap`, 4-space indent) |
| `config/tmux/tmux.conf` | `minimal` → `~/.config/tmux/tmux.conf` | Minimal `tmux` config (`Ctrl+s` prefix, vi copy-mode, Catppuccin Mocha) |
| `config/apt/minimal.txt` | `minimal` *(via `--packages`)* | Baseline CLI `apt` packages |
| `config/firefox/user.js` | `full` → `<firefox-profile>/user.js` | Minimal Firefox prefs (512 MB cache cap, HTTPS-only, DoH, less telemetry/clutter) |
| `config/fontconfig/65-thai.conf` | `full` → `~/.config/fontconfig/conf.d/65-thai.conf` | Thai font fallbacks (`Tlwg Typo` for monospace, `Noto Looped Thai` for sans-serif) |
| `config/ghostty/config` | `full` → `~/.config/ghostty/config` | Ghostty terminal config (Catppuccin Mocha, Thai monospace fallback, minimal chrome) |
| `config/xdg/xdg-terminals.list` | `full` → `~/.config/xdg/xdg-terminals.list` | Default terminal order (`ghostty` → `Ptyxis` → `GNOME Terminal`) |
| `config/apt/desktop.txt` | `full` *(via `--packages`)* | Extra desktop `apt` packages (`ghostty`, `keyd`, `mpv`, `foliate`, Thai fonts, `wl-clipboard`) |
| `config/apps/install.sh` | *(via `make apps`)* | Idempotent installer for VS Code, LocalSend, Obsidian, and GNOME extensions (Clipboard Indicator, Caffeine, Blur My Shell) |
| `config/keyd/default.conf` | `/etc/keyd/default.conf` *(via `make keyd`)* | System-wide `Caps Lock` → `Esc` (tap) / `Ctrl` (hold) |
| `config/gnome/setup.sh` | *(`gsettings` via `make gnome`)* | Keyboard-only GNOME workspaces (`Super+1..5`), US/Thai input (`Alt+Shift`), minimal polish |
| `config/ufw/setup.sh` | *(`ufw` via `make ufw`)* | Baseline firewall (deny incoming, allow outgoing, LocalSend 53317) |

## New machine bootstrap

1. **Install minimal prerequisites:**
   ```bash
   sudo apt-get update && sudo apt-get install -y git openssh-client make
   ```
2. **Set up SSH for GitHub:**
   ```bash
   ssh-keygen -t ed25519 -C "sklaokli@gmail.com"
   cat ~/.ssh/id_ed25519.pub
   # Add key at GitHub -> Settings -> SSH and GPG keys, then verify:
   ssh -T git@github.com
   ```
3. **Clone and install:**
   ```bash
   mkdir -p ~/Workspace/src
   git clone git@github.com:sklaokli/dotfiles.git ~/Workspace/src/dotfiles
   cd ~/Workspace/src/dotfiles
   make full             # or `make minimal` on a CLI-only server/container
   exec bash -l
   ```
4. **Optional post-install setup (desktop workstation):**
   - Third-party GUI apps & GNOME extensions: `make apps`
   - System keymap (`Caps Lock` → `Esc`/`Ctrl`): `make keyd`
   - GNOME workspaces & desktop polish: `make gnome`
   - Baseline UFW firewall: `make ufw`
   - Update `tldr` cache: `tldr --update`
   - GitHub CLI login: `gh auth login`

## Machine-local overrides (untracked)

Never commit secrets or host-specific settings. Use these untracked files instead:

- `~/.bashrc.local` — sourced at the end of `~/.bashrc`
- `~/.gitconfig.local` — included at the end of `~/.gitconfig` (work email, signing key, etc.)
- `~/.ssh/config.local` — included at the top of `~/.ssh/config` (private/work hosts)
- `~/.config/ghostty/local` — optional override loaded at the end of `~/.config/ghostty/config` (e.g. display-specific `font-size`)
- `~/.config/nvim/local.lua` — optional override loaded at the end of `~/.config/nvim/init.lua`
- `~/.config/tmux/local.conf` — optional override loaded at the end of `~/.config/tmux/tmux.conf`

## Maintenance

- **Validate before committing:**
  ```bash
  make lint
  make install          # should report "ok" for every entry
  ```
- **Check for dangling symlinks** after removing or renaming tracked files:
  ```bash
  find "$HOME" "$HOME/.local/bin" "$HOME/.ssh" "$HOME/.config" \
    "$HOME/.config/git" "$HOME/.config/fontconfig/conf.d" \
    "$HOME/.config/ghostty" "$HOME/.config/nvim" "$HOME/.config/tmux" \
    -maxdepth 1 -xtype l 2>/dev/null
  ```
- **Sync on another machine:**
  ```bash
  git pull --rebase
  make install          # or make minimal / make full if apt lists changed
  ```
- **Test minimal profile in a clean container:**
  ```bash
  make test-docker
  ```
- **Commit convention:** [Conventional Commits](https://www.conventionalcommits.org/) (`type(scope): imperative summary`).
