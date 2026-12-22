# dotfiles

Personal Debian / Ubuntu dotfiles, scripts, and package list.

## Usage

Link dotfiles and scripts into `~` (no `sudo` required):

```bash
./install.sh
```

Bootstrap a new Debian / Ubuntu machine (install `apt` packages from `config/apt/packages.txt` + link dotfiles):

```bash
./install.sh --packages
```

`install.sh` is idempotent: it creates symlinks into `~`, leaves matching symlinks untouched, and backs up any differing existing files (`*.bak.<timestamp>`) before replacing them.

## Layout

Three top-level directories: `config/` (passive configs & package list), `ctl/` (personal CLI & subcommands), and `doc/` (Markdown docs).

| Path in repo | Symlink target | Notes |
| --- | --- | --- |
| `config/bash/.bashrc` | `~/.bashrc` | Interactive bash config |
| `config/bash/.bash_aliases` | `~/.bash_aliases` | Shell aliases |
| `config/bash/.profile` | `~/.profile` | Login shell config and `PATH` |
| `config/git/.gitconfig` | `~/.gitconfig` | Global Git config |
| `config/git/ignore` | `~/.config/git/ignore` | Global Git ignore patterns |
| `config/ssh/config` | `~/.ssh/config` | Non-secret SSH client config (GitHub + multiplexing) |
| `config/apt/packages.txt` | *(read by `install.sh`)* | `apt` package list for `--packages` |
| `ctl/ctl` | `~/.local/bin/ctl` | Personal CLI dispatcher (`ctl/cmd/` subcommands, `ctl/lib/` helpers) |

## Machine-local overrides

Put host-specific settings, secrets, or private entries in untracked local files:
- `~/.bashrc.local` — shell exports, private tokens, or host-specific aliases (sourced automatically by `.bashrc`).
- `~/.gitconfig.local` — machine-specific Git identity, signing keys, or `includeIf` rules (included automatically by `.gitconfig`).
- `~/.ssh/config.local` — private or work SSH host entries (included automatically by `~/.ssh/config`).

## Maintenance

### Editing tracked files
Files in `~` are symlinks into this repo, so editing `~/.bashrc` or `config/bash/.bashrc` modifies the same file. Reload your shell to apply changes:

```bash
source ~/.bashrc   # .bashrc / .bash_aliases
exec bash -l       # .profile / PATH
```

Some tools overwrite symlinks with regular files. Re-run `./install.sh` periodically to detect and restore broken links (differing files are backed up as `*.bak.<timestamp>` so you can diff and merge before deleting them).

### Adding new items
- **Alias**: edit `config/bash/.bash_aliases` and run `source ~/.bashrc`.
- **Subcommand under `ctl`**: create an executable script in `ctl/cmd/<name>` or `ctl/cmd/<subject>/<action>` with `# desc: ...` on line 2 and run `chmod +x` — `ctl` discovers and tab-completes it automatically (no `install.sh` re-run needed).
- **Config file**: add it under `config/<tool>/` (e.g., `config/vim/.vimrc`), add a `link_file` entry in `install.sh` (and `ctl/cmd/dot/health`), and run `./install.sh`.
- **`apt` package**: add it to `config/apt/packages.txt` (or run `ctl dot sync` after `sudo apt install`), and put packages to skip from auto-sync in `config/apt/packages.ignore`.

### Removing or renaming tracked files
`install.sh` does not delete old links. After removing or renaming a file in the repo (and updating `install.sh` if needed), check for and delete dangling symlinks:

```bash
find "$HOME" "$HOME/.local/bin" "$HOME/.config/git" "$HOME/.ssh" -maxdepth 1 -xtype l
```

### `ctl` command conventions
`ctl` uses a **subject-first** (`ctl <subject> <action>`) grammar with **single-word commands**, similar to `docker` and `gh`:
- **Placement**:
  - **Subject folder (`ctl/cmd/<subject>/<action>`)** for domain, tool, or platform commands (`auth/health`, `dot/health`, `dot/info`, `dot/sync`, `git/status`, `sys/banner`, `sys/clean`, `sys/health`, `sys/info`, `sys/port`, `wsl/fix`). Max depth is 2 levels.
  - **Flat (`ctl/cmd/<name>`)** for general-purpose file or dev utilities (`dump`, `sandbox`).
- **Naming**:
  - **Single lowercase word** per segment, full words (avoid hyphens or abbreviations in command names; push specifics into `--flags`, e.g., `ctl wsl fix --docker`, `ctl sys clean --dry-run`).
  - **No `.sh` extension** on executables in `ctl/cmd/`; reserve `.sh` strictly for sourced libraries in `ctl/lib/`.
  - **Short singular subjects** (`auth`, `dot`, `git`, `sys`, `wsl`) and **consistent shared actions** (`health` for read-only diagnostics, `info` for inventory, `status` for state overview, `clean` for removal, `fix` for workarounds). Never repeat the subject inside the action.
- **Flags & contract**:
  - Long-only `--kebab-case` flags; `-h` (for `--help`) is the only single-letter short flag, and `-h, --help` is always listed last under `Options:`.
  - Value flags accept both `--flag value` and `--flag=value`.
  - Reuse standard flag names for the same meaning: `--all` (expand full details), `--offline` (skip/disable network), `--dry-run` (preview without changes), `--quiet` (suppress output), `--list` (list saved items).
  - Line 2 has `# desc: <summary>` (powers `ctl help`).
  - Destructive or elevated actions require an explicit flag or confirmation prompt (`--kill`, `--root`).
  - Status/dashboard commands source `ctl/lib/style.sh`; file/pipe utilities output plain text.

### Validating before committing
```bash
ctl dot health
```

Or run the individual checks manually:
```bash
bash -n install.sh config/bash/.bashrc config/bash/.bash_aliases config/bash/.profile ctl/ctl
shellcheck -x -P SCRIPTDIR install.sh ctl/ctl ctl/lib/* $(find ctl/cmd -type f)
./install.sh   # should report "ok" for every entry
```

### Commit convention
Use [Conventional Commits](https://www.conventionalcommits.org/) (`type(scope): description`), e.g. `feat(vim): add minimal .vimrc`, `fix(install): handle spaces in paths`, `docs(readme): update layout table`, `refactor(apt): reorganize package list`, `chore: remove unused alias`.

### Syncing on another machine
```bash
git pull --rebase
./install.sh   # or ./install.sh --packages if config/apt/packages.txt changed
```

## Testing in a clean container

```bash
docker run --rm -it -v "$HOME/src/dotfiles:/root/dotfiles:ro" debian:trixie bash -c '/root/dotfiles/install.sh --packages && exec bash -l'
```

## Docs

- [doc/bootstrap.md](doc/bootstrap.md) — step-by-step new machine / WSL setup
- [doc/cheatsheet.md](doc/cheatsheet.md) — quick reference for scripts, aliases, and defaults
- [doc/linux-cli-roadmap.md](doc/linux-cli-roadmap.md) — Linux-native, keyboard-only CLI roadmap and learning resources
- [doc/linux-ideas.md](doc/linux-ideas.md) — backlog of Linux tools & ideas to explore
