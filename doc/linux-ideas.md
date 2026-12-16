# Linux Tools & Ideas to Explore

A running checklist of Linux / CLI tools and workflows to try out and potentially add to `dotfiles`.

## Quick Wins (Start Here)

- [ ] **`fzf`** (`apt install fzf`) — Fuzzy finder for shell history (`Ctrl-R`), files (`Ctrl-T`), and directories (`Alt-C`).
  - Try: source `/usr/share/doc/fzf/examples/key-bindings.bash` in `~/.bashrc.local`.
- [ ] **`ripgrep`** (`apt install ripgrep`, command `rg`) — Fast, `.gitignore`-aware replacement for `grep`.
  - Try: `rg "pattern"`
- [ ] **`tmux`** (`apt install tmux`) — Detachable terminal sessions, panes, and per-project workspaces.
  - Try: `tmux new -s work` (detach with `Ctrl-b d`, reattach with `tmux attach -t work`).

## Navigation & Per-Directory Environments

- [ ] **`zoxide`** (`apt install zoxide`) — Smarter `cd` based on frequency and recency.
  - Try: add `eval "$(zoxide init bash)"` to `~/.bashrc.local`, then use `z <partial-dir-name>`.
- [ ] **`direnv`** (`apt install direnv`) — Auto-load/unload env vars and `PATH` per directory via `.envrc`.
  - Try: add `eval "$(direnv hook bash)"` to `~/.bashrc.local`, create `.envrc`, run `direnv allow`.

## Modern CLI Upgrades

- [ ] **`fd`** (`apt install fd-find`, binary `fdfind` on Debian) — Fast, `.gitignore`-aware replacement for `find`.
  - Tip: `alias fd='fdfind'` in `bash/.bash_aliases`.
- [ ] **`entr`** (`apt install entr`) — Re-run any command automatically when files change.
  - Try: `find src -name '*.cpp' | entr -c make test`
- [ ] **`git-delta`** (`apt install git-delta`) — Syntax-highlighted, side-by-side diffs for `git diff` / `git log -p`.
  - Try: set `core.pager = delta` in `.gitconfig`.
- [ ] **`jq`** (`apt install jq`) — Query and transform JSON in shell pipelines.
  - Try: `docker inspect <container> | jq '.[0].State'`

## Built-In Git & Bash Power Features

- [ ] **`git worktree`** — Check out multiple branches in separate directories at the same time.
  - Try: `git worktree add ../repo-branch <branch>`
- [ ] **`git rerere`** — Remember and reuse merge/rebase conflict resolutions automatically.
  - Try: `git config --global rerere.enabled true`
- [ ] **`git bisect`** — Binary-search commit history to find the commit that introduced a bug.
  - Try: `git bisect start`, `git bisect bad`, `git bisect good <commit>` (or automate with `git bisect run <script>`).
- [ ] **Bash process substitution `<(...)`** — Pass command output where a filename is expected, with no temp files.
  - Try: `diff -u <(sort file1) <(sort file2)`

## System & Debugging

- [ ] **`strace`** (`apt install strace`) — Trace syscalls made by a process (great for C/C++ and networking bugs).
  - Try: `strace -f -e trace=network,file ./your_binary`
- [ ] **`ss`** (built-in via `iproute2`) — Modern, faster replacement for `netstat`.
  - Try: `ss -tulpn`
- [ ] **`ncdu`** (`apt install ncdu`) — Interactive disk-usage analyzer in the terminal.
  - Try: `ncdu ~`

## Clean-Home & Automation

- [ ] **SSH connection multiplexing** (`~/.ssh/config`) — Reuse SSH sockets for near-instant repeat `ssh`/`scp`/`git push`.
  - Config snippet:
    ```sshconfig
    Host *
        ControlMaster auto
        ControlPath ~/.ssh/cm-%r@%h:%p
        ControlPersist 10m
    ```
- [ ] **Systemd user timers** (`~/.config/systemd/user/`) — Version-controllable replacement for `cron` with `journalctl --user` logs and `Persistent=true` catch-up.
- [ ] **`xdg-ninja`** — Audits `~` and shows env vars to move cluttered dotfiles into `~/.config`, `~/.local/share`, and `~/.cache`.
