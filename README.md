# dotfiles

Personal Debian WSL dotfiles, scripts, and package list.

## Usage

```bash
./install.sh
```

`install.sh` is idempotent: it creates symlinks into `~`, leaves matching symlinks untouched, and backs up any differing existing files before replacing them.

## Restore apt packages

```bash
sudo apt-get update && xargs -a ~/doc/packages.txt sudo apt-get install -y
```
