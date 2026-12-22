# Linux-Native, Keyboard-Only CLI Roadmap

Becoming a Linux-native, keyboard-only CLI user is best approached in layers. The secret is **shared muscle memory**: once you learn Vim-style navigation and Unix composability, the same keybindings work across your shell, editor, terminal multiplexer, window manager, and browser.

Here is a practical roadmap, roughly in the order to learn it.

## 1. Core Keyboard Ergonomics & Shell Fluency

Your terminal shell (`bash` or `zsh`) is your main interface.

- **Remap `Caps Lock`:** Map it to `Esc` (or `Ctrl` when held, `Esc` when tapped) using `keyd` or `xkb`. This saves your pinky in Vim and the shell.
- **Readline / Shell Shortcuts:** Learn `Ctrl+R` (reverse search history), `Ctrl+A`/`Ctrl+E` (start/end of line), `Ctrl+W` (delete word), `Ctrl+U`/`Ctrl+K` (clear line), `Ctrl+Z` + `fg`/`bg` (job control).
- **Unix Composition:** Master pipes (`|`), redirection (`>`, `>>`, `2>&1`), globbing, environment variables, and writing small shell scripts/aliases.
- **Essential CLI Tools:**
  - **Classics:** `grep`, `find`, `sed`, `awk`, `tar`, `ssh`, `rsync`, `curl`, `man`, `less`.
  - **Modern keyboard-centric upgrades:** **`fzf`** (fuzzy finder—arguably the single biggest boost to keyboard speed), `ripgrep` (`rg`), `fd`, `zoxide` (smart `cd`), `jq` (JSON), `bat`.

## 2. Modal Editing (Vim / Neovim)

Learning Vim motions is the highest-leverage skill for a mouseless workflow because dozens of Linux tools reuse them.

- Start by running `vimtutor` in your terminal.
- Focus on **motions and text objects** (`hjkl`, `w`/`b`/`e`, `f`/`t`, `/search`, `ci"`, `di(`, `vap`) rather than memorizing plugins.
- Once comfortable, move to **Neovim** (or Emacs if you prefer its ecosystem) for code, configs, and note-taking.

## 3. Terminal Multiplexing (`tmux` or `zellij`)

Instead of opening multiple terminal windows or tabs with a mouse:

- Learn **`tmux`** (industry standard, works great over SSH) or **`zellij`** (friendlier defaults).
- Master sessions, windows, split panes, detaching/reattaching, and **vi copy-mode** (selecting and yanking terminal output using only the keyboard).

## 4. Linux System Fundamentals ("Linux Native")

To feel truly at home on Linux rather than fighting it:

- **Filesystem Hierarchy:** Understand what lives in `/etc` (configs), `/var` (logs/variable data), `/usr`, `/proc` & `/sys` (kernel state), `/dev`, and `~/.config` (XDG user configs).
- **Permissions & Users:** `chmod`, `chown`, users/groups, `sudo`.
- **System & Process Management:** `systemd` (`systemctl`, `journalctl`), `ps`, `kill`/`pkill`, `htop`/`btop`, `df`/`du`/`ncdu`.
- **Networking & Storage:** `ip`, `ss`, `nmcli` (manage Wi-Fi from CLI), `mount`/`lsblk`, `fstab`.
- **Package Management & Dotfiles:** Learn your distro's package manager deeply (`pacman`, `apt`, `dnf`, or `nix`) and keep your `~/.config` dotfiles in Git (e.g., with GNU `stow` or a bare Git repo) so your environment is reproducible.

## 5. TUI (Terminal User Interface) Replacements

Swap GUI apps for keyboard-driven terminal tools as you need them:

- **File manager:** `yazi` or `lf` (fast, Vim keys, image previews)
- **Git:** `git` CLI + `lazygit`
- **System / Disk:** `btop`, `ncdu` or `dust`
- **Media & Comms (optional):** `mpv` (video), `cmus`/`rmpc` (music), `aerc`/`neomutt` (email), `newsboat` (RSS), `zathura` (PDF viewer with Vim keys)

## 6. The Mouseless Desktop (When You Still Need GUI Apps)

Even CLI purists usually need a web browser. Eliminate the mouse at the window-manager level:

- **Tiling Window Manager (WM):** Switch from a traditional desktop (GNOME/KDE) to **Hyprland** or **Sway** (Wayland), or **i3** / **dwm** (X11). Windows tile automatically, and you switch apps/workspaces via `Super + 1..9` and `Super + h/j/k/l`.
- **App Launcher:** `fuzzel`, `rofi`, or `dmenu` to launch apps, clipboard history, and custom scripts via keyboard.
- **Keyboard-Driven Browser:** Install **Tridactyl** (Firefox) or **Vimium** (Chrome/Firefox), or try **qutebrowser**. They let you press `f` to overlay letter hints on every clickable link on a page—no mouse needed.
- **Edge-case fallback:** Tools like `wl-kbptr` or `warpd` let you drive the cursor with the keyboard for the rare website that refuses to work without a pointer.

## How to Transition Without Burning Out

Don't switch everything in one weekend—follow this sequence over a few weeks:

- **Week 1–2:** Learn Vim motions (`vimtutor`), shell shortcuts, and `fzf`.
- **Week 3–4:** Adopt `tmux`, `lazygit`, and `yazi` for daily terminal work.
- **Week 5–6:** Install **Vimium/Tridactyl** in your browser and try a **tiling WM** (Sway, i3, or Hyprland).
- **Daily Drill:** Unplug your mouse for 1 hour a day. Every time you reach for it, write down *why*, then learn the CLI command or add a keybinding for that exact action.

---

## Recommended Videos & Tutorials

There isn't a single video that covers everything well, but a handful of standout series together cover the entire stack from zero to a full mouseless Linux workflow.

### 1. Best All-in-One Starting Points

- **MIT: The Missing Semester of Your CS Education** — [missing.csail.mit.edu](https://missing.csail.mit.edu/) | [YouTube](https://www.youtube.com/@MissingSemester)  
  The gold-standard free course for thinking like a CLI native. Covers the shell, shell scripting, Vim, data wrangling (`grep`, `sed`, `awk`), `tmux`, SSH, dotfiles, and Git in ~10 lectures with exercises.
- **Typecraft ("for Newbs" Series)** — [typecraft.dev](https://typecraft.dev) | [YouTube @typecraft_dev](https://www.youtube.com/@typecraft_dev)  
  The closest thing to an end-to-end modern mouseless Linux curriculum, with beginner-friendly playlists for:
  - *Neovim for Newbs*
  - *Tmux for Newbs*
  - *Hyprland for Newbs* (tiling window manager + launchers + status bars)

### 2. Linux Fundamentals & Bash

- **Learn Linux TV** — [learnlinux.tv](https://www.learnlinux.tv) (YouTube: *Learn Linux TV*)  
  Clear, no-nonsense tutorials on how Linux works under the hood. Start with the **Linux Crash Course**, **Writing Bash Scripts**, and **tmux** playlists.
- **Linux Journey** — [linuxjourney.com](https://linuxjourney.com/)  
  Fast, bite-sized interactive reading guide for permissions, filesystem layout, `systemd`, processes, and networking.

### 3. Vim Motions & Neovim

- **`vimtutor`** (already on most Linux systems) — Run `vimtutor` in your terminal first (~30 minutes).
- **ThePrimeagen — *Vim As Your Editor* playlist** — [YouTube @ThePrimeagen](https://www.youtube.com/@ThePrimeagen)  
  Short videos teaching horizontal/vertical motions and editing text without arrow keys or a mouse.
- **TJ DeVries — *Kickstart.nvim* walkthrough** (YouTube) — Watch when ready to set up Neovim cleanly without copying bloated configs.

### 4. Modern CLI Tools, Dotfiles & Tiling WMs

- **Dreams of Autonomy** (YouTube: *Dreams of Autonomy*)  
  Concise deep dives on modern terminal upgrades (`fzf`, `zoxide`, `zsh`, `tmux`) and managing dotfiles with Git + **GNU Stow** (*"Stow has forever changed the way I manage my dotfiles"*).
- **Bread on Penguins** (YouTube)  
  Practical videos on living purely in Linux, shell scripting, tiling WMs, and TUI tools.

### 5. Hands-On Practice

Watching CLI videos without typing won't build muscle memory—pair them with:

- **OverTheWire: Bandit** — [overthewire.org/wargames/bandit](https://overthewire.org/wargames/bandit/)  
  Free SSH puzzle game where each level forces you to use real Linux commands (`find`, `grep`, `ssh`, permissions, pipes) to get the password for the next level.
- **Vim Adventures** — [vim-adventures.com](https://vim-adventures.com/)  
  Short Zelda-style browser game to drill `hjkl` and basic motions early on.

### Suggested Starting Order

1. Watch **MIT Missing Semester** lectures 1–5 while playing **OverTheWire: Bandit** (levels 0–20).
2. Run **`vimtutor`**, then watch **ThePrimeagen's *Vim As Your Editor***.
3. Follow **Typecraft's *Tmux*** → ***Neovim*** → ***Hyprland*** playlists, and use **Dreams of Autonomy's** `stow` video to back up your configs as you go.
