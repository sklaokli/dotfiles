# dotfiles

Personal Debian / Ubuntu dotfiles, scripts, and package list.

## Usage

Link dotfiles and scripts into `~` (no `sudo` required):

```bash
./install.sh
```

Bootstrap a new Debian / Ubuntu machine (install `apt` packages from `apt/packages.txt` + link dotfiles):

```bash
./install.sh --packages
```

`install.sh` is idempotent: it creates symlinks into `~`, leaves matching symlinks untouched, and backs up any differing existing files (`*.bak.<timestamp>`) before replacing them.

## Layout

| Path in repo | Symlink target | Notes |
| --- | --- | --- |
| `bash/.bashrc` | `~/.bashrc` | Interactive bash config |
| `bash/.bash_aliases` | `~/.bash_aliases` | Shell aliases |
| `bash/.profile` | `~/.profile` | Login shell config and `PATH` |
| `git/.gitconfig` | `~/.gitconfig` | Global Git config |
| `git/ignore` | `~/.config/git/ignore` | Global Git ignore patterns |
| `apt/packages.txt` | *(read by `install.sh`)* | `apt` package list for `--packages` |
| `bin/*` | `~/.local/bin/<name>` | Executable helper scripts (auto-linked) |

## Machine-local overrides

Put host-specific shell settings, secrets, or private environment variables in `~/.bashrc.local` (not tracked in Git). `.bashrc` sources it automatically if present.

## Maintenance

### Editing tracked files
Files in `~` are symlinks into this repo, so editing `~/.bashrc` or `bash/.bashrc` modifies the same file. Reload your shell to apply changes:

```bash
source ~/.bashrc   # .bashrc / .bash_aliases
exec bash -l       # .profile / PATH
```

Some tools overwrite symlinks with regular files. Re-run `./install.sh` periodically to detect and restore broken links (differing files are backed up as `*.bak.<timestamp>` so you can diff and merge before deleting them).

### Adding new items
- **Alias**: edit `bash/.bash_aliases` and run `source ~/.bashrc`.
- **Script in `bin/`**: create `bin/<name>`, run `chmod +x bin/<name>`, then run `./install.sh`.
- **Config file**: add it under a topical directory (e.g., `vim/.vimrc`), add a `link_file` entry in `install.sh`, and run `./install.sh`.
- **`apt` package**: add it alphabetically to `apt/packages.txt` (blank lines and `#` comments are ignored) and run `./install.sh --packages`.

### Removing or renaming tracked files
`install.sh` does not delete old links. After removing or renaming a file in the repo (and updating `install.sh` if needed), check for and delete dangling symlinks:

```bash
find "$HOME" "$HOME/.local/bin" "$HOME/.config/git" -maxdepth 1 -xtype l
```

### Validating before committing
```bash
dotcheck
```

Or run the individual checks manually:
```bash
bash -n install.sh bash/.bashrc bash/.bash_aliases bash/.profile
shellcheck install.sh bin/*
shfmt -d install.sh bin/*
./install.sh   # should report "ok" for every entry
```

### Commit convention
Use [Conventional Commits](https://www.conventionalcommits.org/) (`type(scope): description`), e.g. `feat(vim): add minimal .vimrc`, `fix(install): handle spaces in paths`, `docs(readme): update layout table`, `refactor(apt): reorganize package list`, `chore: remove unused alias`.

### Syncing on another machine
```bash
git pull --rebase
./install.sh   # or ./install.sh --packages if apt/packages.txt changed
```

## Testing in a clean container

```bash
docker run --rm -it -v "$HOME/src/dotfiles:/root/dotfiles:ro" debian:trixie bash -c '/root/dotfiles/install.sh --packages && exec bash -l'
```

## Docs

- [doc/bootstrap.md](doc/bootstrap.md) — step-by-step new machine / WSL setup
- [doc/cheatsheet.md](doc/cheatsheet.md) — quick reference for scripts, aliases, and defaults
- [doc/linux-ideas.md](doc/linux-ideas.md) — backlog of Linux tools & ideas to explore
