# Personal Cheatsheet

Quick reference for custom scripts, aliases, and defaults configured in this repository.

## Personal CLI (`ctl`)

Single entrypoint linked to `~/.local/bin/ctl` (with Bash tab-completion); subcommands live in `ctl/cmd/` and shared helpers in `ctl/lib/`. Run `ctl help` anytime to list all commands.

| Command | Usage | What it does |
| --- | --- | --- |
| `ctl help` | `ctl help [group]` | Dynamically lists available commands and descriptions. |
| `ctl bak` | `ctl bak <path>...` | Creates timestamped backup copies (`<path>.bak.<YYYYMMDDHHMMSS>`) of files or directories using `cp -a`. |
| `ctl cat-tree` | `ctl cat-tree [relative-dir]` | Prints every file under `relative-dir` (default `.`) in sorted order with `========== ./path ==========` headers, skipping `.git/`. Rejects absolute paths. |
| `ctl health auth` | `ctl health auth [--offline]` | Read-only check of Git identity, SSH keys/permissions, GitHub SSH auth, `gh` CLI login, Docker access, and local override files. |
| `ctl health dotfiles` | `ctl health dotfiles` | Validates the dotfiles repo: shell syntax, ShellCheck, executable permissions, expected symlinks, dangling links, and Git status. |
| `ctl health system` | `ctl health system` | Read-only OS health & cleanup report (SysV / OpenRC boot style): RAM, top processes, disk/home breakdown, `apt`/journald/Docker/cache bloat, services, and listening ports. |
| `ctl wsl docker-fix` | `ctl wsl docker-fix` | Idempotently inserts an `iptables` NAT `DOCKER` `RETURN` rule for loopback `127.0.0.1:443` traffic on WSL2 (requires active `docker` systemd service and `sudo`). |

## Bash Aliases (`config/bash/.bash_aliases`)

Display-only default options on standard commands:

| Alias | Expands to | Purpose |
| --- | --- | --- |
| `grep` | `grep --color=auto` | Highlighted matches |
| `diff` | `diff --color=auto` | Colored diffs |
| `ip` | `ip --color=auto` | Colored interface/route output |
| `df` | `df -h` | Human-readable disk usage |
| `free` | `free -h` | Human-readable memory usage |

## Bash Settings (`config/bash/.bashrc` & `config/bash/.profile`)

- **History**: `HISTCONTROL=ignoreboth` (ignores duplicates and leading-space commands), `histappend`, `HISTSIZE=20000`, `HISTFILESIZE=50000`.
  - Tip: prefix sensitive commands with a leading space to keep them out of `~/.bash_history`.
- **PATH**: `~/.local/bin` is prepended without duplicates.
- **Editor & pager**: `EDITOR=vim`, `VISUAL=vim`, `LESS='-iFRX'` (smart-case search, quit on 1 screen, raw ANSI colors, keep output on exit), `LESSHISTFILE='-'` (no `~/.lesshst`).
- **Local overrides**: put untracked, host-specific shell config in `~/.bashrc.local`.

## Git Defaults (`config/git/.gitconfig` & `config/git/ignore`)

- Default branch: `main`, editor: `vim`.
- `fetch.prune = true` — automatically drops stale `origin/*` refs deleted on the remote.
- `diff.algorithm = histogram` — cleaner diffs when refactoring blocks/functions.
- `merge.conflictStyle = zdiff3` — shows `yours`, `base` (`|||||||`), and `theirs` during conflicts.
- `rerere.enabled = true` — remembers and reuses repeated merge/rebase conflict resolutions.
- Global ignore (`~/.config/git/ignore`): ignores `*.swp`, `*.swo`, `*~`, `.backup/`, `.DS_Store`, `Thumbs.db`.
- Local overrides: put machine-specific Git settings (e.g. work email or signing key) in untracked `~/.gitconfig.local`.

## SSH Defaults (`config/ssh/config`)

- `github.com`: uses `User git`, `~/.ssh/id_ed25519`, `IdentitiesOnly yes`, and `ControlMaster no` (GitHub closes sessions per operation).
- Other hosts: `AddKeysToAgent yes` + connection multiplexing (`ControlMaster auto`, `ControlPath ~/.ssh/cm-%C`, `ControlPersist 10m`).
- Local overrides: put private or work hosts in untracked `~/.ssh/config.local`.

## Useful Installed Tools (`config/apt/packages.txt`)

- `gh` — GitHub CLI (`gh auth status`, `gh repo create`, `gh pr create`, `gh ssh-key add`)
- `shellcheck <script>` — static analysis / linting for shell scripts
- `shfmt -d <script>` / `shfmt -w <script>` — check or format shell scripts
- `tree -L 2` — print directory tree to depth 2
- `gdb` — C/C++ debugger
