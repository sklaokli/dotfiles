# Personal Cheatsheet

Quick reference for custom scripts, aliases, and defaults configured in this repository.

## Custom Scripts (`~/.local/bin`)

| Command | Usage | What it does |
| --- | --- | --- |
| `bak` | `bak <path>...` | Creates timestamped backup copies (`<path>.bak.<YYYYMMDDHHMMSS>`) of files or directories using `cp -a`. |
| `cat-tree` | `cat-tree [relative-dir]` | Prints every file under `relative-dir` (default `.`) in sorted order with `========== ./path ==========` headers, skipping `.git/`. Rejects absolute paths. |
| `dotcheck` | `dotcheck` | Validates the dotfiles repo: shell syntax, ShellCheck, `bin/*` executable permissions, expected symlinks, dangling symlinks, and Git status. |
| `wsl-docker-fix` | `wsl-docker-fix` | Idempotently inserts an `iptables` NAT `DOCKER` `RETURN` rule for loopback `127.0.0.1:443` traffic on WSL (requires active `docker` systemd service and `sudo`). |

## Bash Aliases (`bash/.bash_aliases`)

Display-only default options on standard commands:

| Alias | Expands to | Purpose |
| --- | --- | --- |
| `grep` | `grep --color=auto` | Highlighted matches |
| `diff` | `diff --color=auto` | Colored diffs |
| `ip` | `ip --color=auto` | Colored interface/route output |
| `df` | `df -h` | Human-readable disk usage |
| `free` | `free -h` | Human-readable memory usage |

## Bash Settings (`bash/.bashrc` & `bash/.profile`)

- **History**: `HISTCONTROL=ignoreboth` (ignores duplicates and leading-space commands), `histappend`, `HISTSIZE=20000`, `HISTFILESIZE=50000`.
  - Tip: prefix sensitive commands with a leading space to keep them out of `~/.bash_history`.
- **PATH**: `~/.local/bin` is prepended without duplicates.
- **Editor & pager**: `EDITOR=vim`, `VISUAL=vim`, `LESS='-iFRX'` (smart-case search, quit on 1 screen, raw ANSI colors, keep output on exit), `LESSHISTFILE='-'` (no `~/.lesshst`).
- **Local overrides**: put untracked, host-specific shell config in `~/.bashrc.local`.

## Git Defaults (`git/.gitconfig` & `git/ignore`)

- Default branch: `main`, editor: `vim`.
- `fetch.prune = true` — automatically drops stale `origin/*` refs deleted on the remote.
- `diff.algorithm = histogram` — cleaner diffs when refactoring blocks/functions.
- `merge.conflictStyle = zdiff3` — shows `yours`, `base` (`|||||||`), and `theirs` during conflicts.
- `rerere.enabled = true` — remembers and reuses repeated merge/rebase conflict resolutions.
- Global ignore (`~/.config/git/ignore`): ignores `*.swp`, `*.swo`, `*~`, `.backup/`, `.DS_Store`, `Thumbs.db`.

## Useful Installed Tools (`apt/packages.txt`)

- `shellcheck <script>` — static analysis / linting for shell scripts
- `shfmt -d <script>` / `shfmt -w <script>` — check or format shell scripts
- `tree -L 2` — print directory tree to depth 2
- `gdb` — C/C++ debugger
