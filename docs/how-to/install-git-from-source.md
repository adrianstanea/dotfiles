# Install a newer Git from source

Distro Git often lags behind. With `features.gitSource` (on by default in the workstation profile), the `git_source` Ansible role builds the Git release pinned in `gitSource` (`home/.chezmoidata/tools.yaml`) into `/usr/local`. The tarball is checked against the pinned sha256.

## How it runs

The role runs as part of the system provisioning ([chezmoi scripts](../reference/chezmoi-scripts.md#system-provisioning-ansible)). It does nothing when `/usr/local/bin/git --version` already matches the pin. Otherwise it:

1. installs the build dependencies (apt, dnf, pacman or zypper);
2. installs Rust into `~/.cargo` with the pinned rustup-init, as you, if `cargo` is missing (Git builds Rust code by default);
3. downloads and unpacks the tarball, then runs `./configure` and `make` as you;
4. runs `make install` as root, and deletes the build directory.

## Upgrade Git

1. Pick the release from <https://www.kernel.org/pub/software/scm/git/> and copy its line from `sha256sums.asc`.
2. Set `gitSource.version` and `gitSource.sha256` in `home/.chezmoidata/tools.yaml`.
3. Run `chezmoi apply`, or just this role: `mise run provision --tags git_source`.

## Turn it off

Set `features.gitSource = false` (see [Choose a profile and compose features](toggle-features.md)). The installed Git stays in place.
