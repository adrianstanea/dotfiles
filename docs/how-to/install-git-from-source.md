# Install the latest Git from source

Distro Git often lags behind. `scripts/install-git-from-source` builds the latest stable release. It works on its own: it needs only bash, a working `git`, `sudo` (or root) and network access, not chezmoi.

## With chezmoi (default)

`features.gitSource` is on by default, so `run_after_12-install-git-source.sh.tmpl` runs the script after **every** `chezmoi apply`. It only rebuilds when `/usr/local/bin/git` is missing or is a different version than the latest tag, so most runs finish quickly.

## By hand

```bash
~/dotfiles/scripts/install-git-from-source                       # latest stable into /usr/local
~/dotfiles/scripts/install-git-from-source --version 2.50.1 --prefix ~/.local
~/dotfiles/scripts/install-git-from-source --force               # rebuild anyway
```

| Option | Effect |
| --- | --- |
| `--prefix DIR` | Install prefix (default `/usr/local`) |
| `--version X.Y.Z` | A specific version instead of the latest stable |
| `--no-deps` | Don't install build dependencies (apt, dnf, pacman or zypper) |
| `--no-rust` | Build without Rust (`NO_RUST=1`); no rustup or cargo needed |
| `--force` | Rebuild even if that version is installed |

If `cargo` is missing, the script installs Rust with the official rustup installer, because Git builds Rust code by default. Pass `--no-rust` to avoid that.

## Turn it off

Set `features.gitSource = false` (see [Turn features on or off](toggle-features.md)). The installed Git stays in place.
