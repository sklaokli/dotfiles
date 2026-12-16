# dotfiles

Personal Debian / Ubuntu dotfiles, scripts, and package list.

## Usage

Link dotfiles and scripts into `~` (no `sudo` required):

```bash
./install.sh
```

Bootstrap a new Debian / Ubuntu machine (install `apt` packages from `doc/packages.txt` + link dotfiles):

```bash
./install.sh --packages
```

`install.sh` is idempotent: it creates symlinks into `~`, leaves matching symlinks untouched, and backs up any differing existing files before replacing them.

## Machine-local overrides

Put host-specific shell settings or private environment variables in `~/.bashrc.local` (not tracked in Git). `.bashrc` sources it automatically if present.

## Testing in a clean container

```bash
docker run --rm -it -v "$HOME/src/dotfiles:/root/dotfiles:ro" debian:trixie bash -c '/root/dotfiles/install.sh --packages && exec bash -l'
```
