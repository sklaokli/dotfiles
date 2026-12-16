# New Machine Bootstrap

Manual steps to set up a fresh Debian / Ubuntu (or WSL) machine around `install.sh`.

## 1. Install minimal prerequisites

```bash
sudo apt-get update
sudo apt-get install -y git openssh-client
```

## 2. Set up SSH for GitHub

Generate a key if this machine doesn't have one yet:

```bash
ssh-keygen -t ed25519 -C "sklaokli@gmail.com"
cat ~/.ssh/id_ed25519.pub
```

Add the public key to GitHub (`Settings -> SSH and GPG keys`), then verify:

```bash
ssh -T git@github.com
```

## 3. Create workspace layout & clone dotfiles

```bash
mkdir -p ~/src ~/tmp
git clone git@github.com:sklaokli/dot-files.git ~/src/dotfiles
```

## 4. Install packages and link dotfiles

```bash
cd ~/src/dotfiles
./install.sh --packages
exec bash -l
```

## 5. Post-install machine setup

- **GitHub CLI (`gh`) login** (optional — lets you manage repos/PRs and upload SSH keys from CLI):
  ```bash
  gh auth login
  ```
- **Docker without `sudo`** (if using local Docker):
  ```bash
  sudo usermod -aG docker "$USER"
  ```
  Log out and back in (or restart WSL) for group membership to take effect.
- **WSL Docker loopback fix** (WSL only, when Docker is running):
  ```bash
  ctl wsl docker-fix
  ```
- **Machine-local shell overrides** (untracked): create `~/.bashrc.local` for host-specific paths, tokens, or work aliases:
  ```bash
  # ~/.bashrc.local — machine-specific settings (not tracked in Git)
  # export SOME_TOKEN="..."
  ```

## 6. Verify

```bash
cd ~/src/dotfiles
./install.sh                  # every line should print "ok"
git config --global --list    # confirm Git identity and defaults
```
