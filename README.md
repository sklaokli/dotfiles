# dotfiles

Personal Debian / Ubuntu dotfiles and curated `apt` package list.

## Scope

Keep this repo focused on **how you work**, not what you're currently working on:

- **In scope:** personal configs (shell, editor, terminal, multiplexer, Git, SSH, desktop/keybindings) and universal baseline CLI tools in `config/apt/packages.txt`.
- **Out of scope:** project-specific language toolchains/runtimes, heavy daemons (e.g. Docker), compiled binaries, and secrets or host-specific settings (use the untracked `*.local` overrides below).

## Quick start

Link dotfiles into `~` (no `sudo` required):

```bash
make install          # or ./install.sh
```

Bootstrap a new Debian / Ubuntu machine (install `apt` packages from `config/apt/packages.txt` + link dotfiles):

```bash
make packages         # or ./install.sh --packages
```

Run `make` (or `make help`) to list available targets (`install`, `packages`, `keyd`, `gnome`, `ufw`, `lint`, `fmt`, `test-docker`).

`install.sh` is idempotent: it creates symlinks into `~`, leaves matching symlinks untouched, and backs up any differing existing files (`*.bak.<timestamp>`) before replacing them.

## Layout

All managed configs and packages live under `config/`:

| Path in repo | Symlink target | Notes |
| --- | --- | --- |
| `config/bash/.bashrc` | `~/.bashrc` | Interactive Bash settings (history, prompt, editor, pager) |
| `config/bash/.bash_aliases` | `~/.bash_aliases` | Display-only default options (`--color=auto`, `-h`) |
| `config/bash/.profile` | `~/.profile` | Login shell (`~/.local/bin` on `PATH`, sources `~/.bashrc`) |
| `config/git/.gitconfig` | `~/.gitconfig` | Git identity & defaults (`main`, `histogram`, `zdiff3`, `rerere`) |
| `config/git/ignore` | `~/.config/git/ignore` | Global Git ignore patterns |
| `config/ssh/config` | `~/.ssh/config` | Non-secret SSH client config (GitHub + multiplexing) |
| `config/firefox/user.js` | `<firefox-profile>/user.js` | Minimal Firefox prefs (512 MB cache cap, HTTPS-only, DoH, less telemetry/clutter) |
| `config/fontconfig/65-thai.conf` | `~/.config/fontconfig/conf.d/65-thai.conf` | Thai font fallbacks (`Tlwg Typo` for monospace, `Noto Looped Thai` for sans-serif) |
| `config/ghostty/config` | `~/.config/ghostty/config` | Ghostty terminal config (Catppuccin Mocha, Thai monospace fallback, minimal chrome) |
| `config/nvim/init.lua` | `~/.config/nvim/init.lua` | LazyVim entrypoint (+ optional `~/.config/nvim/local.lua`) |
| `config/nvim/lua/` | `~/.config/nvim/lua` | LazyVim config (Catppuccin Mocha transparent, Wayland/OSC 52 clipboard, Thai `langmap`, 4-space indent) |
| `config/tmux/tmux.conf` | `~/.config/tmux/tmux.conf` | Minimal `tmux` config (`Ctrl+s` prefix, vi copy-mode, Catppuccin Mocha) |
| `config/xdg/xdg-terminals.list` | `~/.config/xdg-terminals.list` | Default terminal order (`ghostty` → `Ptyxis` → `GNOME Terminal`) |
| `config/keyd/default.conf` | `/etc/keyd/default.conf` *(via `make keyd`)* | System-wide `Caps Lock` → `Esc` (tap) / `Ctrl` (hold) |
| `config/gnome/setup.sh` | *(`gsettings` via `make gnome`)* | Keyboard-only GNOME workspaces (`Super+1..5`), US/Thai input (`Alt+Shift`), minimal polish |
| `config/ufw/setup.sh` | *(`ufw` via `make ufw`)* | Baseline firewall (deny incoming, allow outgoing, LocalSend 53317) |
| `config/apt/packages.txt` | *(read by `install.sh`)* | Hand-curated `apt` package list for `--packages` |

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
   make packages
   exec bash -l
   ```
4. **Optional post-install setup:**
   - System keymap (`Caps Lock` → `Esc`/`Ctrl`): `make keyd`
   - GNOME workspaces & desktop polish: `make gnome`
   - Baseline UFW firewall: `make ufw`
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
  make install          # or make packages if config/apt/packages.txt changed
  ```
- **Test in a clean container:**
  ```bash
  make test-docker
  ```
- **Commit convention:** [Conventional Commits](https://www.conventionalcommits.org/) (`type(scope): imperative summary`).
