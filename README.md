# dotfiles

Personal Debian / Ubuntu dotfiles, scripts, and package list.

## Usage

Link dotfiles and scripts into `~` (no `sudo` required):

```bash
make install          # or ./install.sh
```

Bootstrap a new Debian / Ubuntu machine (install `apt` packages from `config/apt/packages.txt` + link dotfiles):

```bash
make packages         # or ./install.sh --packages
```

Run `make` (or `make help`) to list all shortcuts (`install`, `packages`, `health`, `lint`, `fmt`, `sync`, `sync-dry`, `test-docker`).

`install.sh` is idempotent: it creates symlinks into `~`, leaves matching symlinks untouched, and backs up any differing existing files (`*.bak.<timestamp>`) before replacing them.

## Layout

Three top-level directories: `config/` (passive configs & package list), `dt/` (personal CLI & subcommands), and `doc/` (Markdown docs), plus a root `Makefile` for common workflows.

| Path in repo | Symlink target | Notes |
| --- | --- | --- |
| `config/bash/.bashrc` | `~/.bashrc` | Interactive bash config |
| `config/bash/.bash_aliases` | `~/.bash_aliases` | Shell aliases |
| `config/bash/.profile` | `~/.profile` | Login shell config and `PATH` |
| `config/git/.gitconfig` | `~/.gitconfig` | Global Git config |
| `config/git/ignore` | `~/.config/git/ignore` | Global Git ignore patterns |
| `config/ssh/config` | `~/.ssh/config` | Non-secret SSH client config (GitHub + multiplexing) |
| `config/apt/packages.txt` | *(read by `install.sh`)* | `apt` package list for `--packages` |
| `dt/dt` | `~/.local/bin/dt` | Personal CLI dispatcher (`dt/cmd/` subcommands, `dt/lib/` helpers) |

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
- **Subcommand under `dt`**: create an executable script in `dt/cmd/<name>` or `dt/cmd/<subject>/<action>` with `# desc: ...` on line 2 and run `chmod +x` — `dt` discovers and tab-completes it automatically (no `install.sh` re-run needed).
- **Config file**: add it under `config/<tool>/` (e.g., `config/vim/.vimrc`), add a `link_file` entry in `install.sh` (and `dt/cmd/dot/health`), and run `make install`.
- **`apt` package**: add it to `config/apt/packages.txt` (or run `dt dot sync` / `make sync` after `sudo apt install`), and put packages to skip from auto-sync in `config/apt/packages.ignore`.

### Removing or renaming tracked files
`install.sh` does not delete old links. After removing or renaming a file in the repo (and updating `install.sh` if needed), check for and delete dangling symlinks:

```bash
find "$HOME" "$HOME/.local/bin" "$HOME/.config/git" "$HOME/.ssh" -maxdepth 1 -xtype l
```

### `dt` command conventions
`dt` uses a **subject-first** (`dt <subject> <action>`) grammar with **single-word commands**, similar to `docker` and `gh`:
- **Placement**:
  - **Subject folder (`dt/cmd/<subject>/<action>`)** for domain, tool, or platform commands (`auth/health`, `dot/health`, `dot/info`, `dot/sync`, `src/status`, `sys/banner`, `sys/clean`, `sys/health`, `sys/port`). Max depth is 2 levels.
  - **Flat (`dt/cmd/<name>`)** for general-purpose file or dev utilities (`sandbox`).
- **Naming**:
  - **Single lowercase word** per segment, full words (avoid hyphens or abbreviations in command names; push specifics into `--flags`, e.g., `dt sys port --kill`, `dt sys clean --dry-run`).
  - **No `.sh` extension** on executables in `dt/cmd/`; reserve `.sh` strictly for sourced libraries in `dt/lib/`.
  - **Short singular subjects** (`auth`, `dot`, `src`, `sys`) and **consistent shared actions** (`health` for read-only diagnostics, `info` for inventory, `status` for state overview, `clean` for removal). Never repeat the subject inside the action.
- **Flags & contract**:
  - Long-only `--kebab-case` flags; `-h` (for `--help`) is the only single-letter short flag, and `-h, --help` is always listed last under `Options:`.
  - Value flags accept both `--flag value` and `--flag=value`.
  - Reuse standard flag names for the same meaning: `--all` (expand full details), `--offline` (skip/disable network), `--dry-run` (preview without changes), `--quiet` (suppress output), `--list` (list saved items).
  - Line 2 has `# desc: <summary>` (powers `dt help`).
  - Destructive or elevated actions require an explicit flag or confirmation prompt (`--kill`, `--root`).
  - Status/dashboard commands source `dt/lib/style.sh`; file/pipe utilities output plain text.

### Validating before committing
```bash
make health           # or dt dot health
```

Or run the individual checks manually:
```bash
make lint
make install          # should report "ok" for every entry
```

### Commit convention
Use [Conventional Commits](https://www.conventionalcommits.org/) (`type(scope): description`), e.g. `feat(vim): add minimal .vimrc`, `fix(install): handle spaces in paths`, `docs(readme): update layout table`, `refactor(apt): reorganize package list`, `chore: remove unused alias`.

### Syncing on another machine
```bash
git pull --rebase
make install          # or make packages if config/apt/packages.txt changed
```

## Testing in a clean container

```bash
make test-docker
```

## Docs

- [doc/bootstrap.md](doc/bootstrap.md) — step-by-step new machine / WSL setup
- [doc/cheatsheet.md](doc/cheatsheet.md) — quick reference for scripts, aliases, and defaults
- [doc/linux-cli-roadmap.md](doc/linux-cli-roadmap.md) — Linux-native, keyboard-only CLI roadmap and learning resources
- [doc/linux-ideas.md](doc/linux-ideas.md) — backlog of Linux tools & ideas to explore
