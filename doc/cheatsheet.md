# Personal Cheatsheet

Quick reference for custom scripts, aliases, and defaults configured in this repository.

## Personal CLI (`ctl`)

Single entrypoint linked to `~/.local/bin/ctl` (with Bash tab-completion); subcommands live in `ctl/cmd/` and shared helpers in `ctl/lib/`. Run `ctl help` anytime to list all commands.

| Command | Usage | What it does |
| --- | --- | --- |
| `ctl help` | `ctl help [subject]` | Dynamically lists available commands and descriptions. |
| `ctl auth health` | `ctl auth health [--offline]` | Read-only check of Git identity, SSH keys/permissions, GitHub SSH auth, `gh` CLI login, Docker access, and local override files. |
| `ctl bak` | `ctl bak <path>...` | Creates timestamped backup copies (`<path>.bak.<YYYYMMDDHHMMSS>`) of files or directories using `cp -a`. |
| `ctl cat-tree` | `ctl cat-tree [relative-dir]` | Prints every file under `relative-dir` (default `.`) in sorted order with `========== ./path ==========` headers, skipping `.git/`. Rejects absolute paths. |
| `ctl dot health` | `ctl dot health` | Validates the dotfiles repo: shell syntax, ShellCheck, executable permissions, expected symlinks, dangling links, and Git status. |
| `ctl extract` | `ctl extract <archive>...` | Tarbomb-safe universal unpacker (`.tar.*`, `.zip`, `.gz`, `.bz2`, `.xz`); puts multi-entry archives into a subfolder automatically. |
| `ctl git prune-gone` | `ctl git prune-gone [--fetch] [--delete]` | Lists (or with `--delete`, safely removes) local branches whose remote tracking branch is `[gone]`. |
| `ctl git status` | `ctl git status [root-dir]` | Dashboard of branch, dirty files, and ahead/behind status for all Git repos under `~/src` (or `root-dir`). |
| `ctl sandbox` | `ctl sandbox [--tmp] [--ro] [--no-net] [--root] <preset\|image> [cmd...]` | Launches a disposable `--rm` Docker dev sandbox as your host UID:GID (`debian`, `ubuntu`, `alpine`, `python`, `node`, `go`, `rust`, `c`, or any image). |
| `ctl sys banner` | `ctl sys banner [--ascii]` | Fast startup MOTD banner (`deepthought` ASCII art + OS, uptime, load, RAM, disk); auto-runs on interactive top-level shells (`CTL_NO_BANNER=1` to mute). |
| `ctl sys clean` | `ctl sys clean [--dry-run]` | Safe interactive cleanup companion to `ctl sys health` (journal logs, `apt`, Docker build cache, stale `~/*.bak.*`). |
| `ctl sys health` | `ctl sys health` | Read-only OS health & cleanup report (SysV / OpenRC boot style): RAM, top processes, disk/home breakdown, `apt`/journald/Docker/cache bloat, services, and listening ports. |
| `ctl sys port` | `ctl sys port [--kill] [port]` | Lists listening TCP/UDP ports or inspects (and with `--kill`, prompts to terminate) the process holding a specific port. |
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
