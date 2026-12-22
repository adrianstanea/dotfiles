# Prepare an existing machine for Ansible provisioning

The system installers now run through Ansible instead of separate chezmoi
shell scripts. The first apply after updating the dotfiles can install or
upgrade system packages and change the login shell. Review the proposed
changes before applying them.

## Preview the first run

Update the checkout, ensure mise is available, then run the playbook in check
mode:

```bash
cd ~/git-repos/adrianstanea/dotfiles
git pull --ff-only
mise run provision --check --diff
```

If sudo needs a password, run the preview in a terminal where you can answer
the prompt. The preview does not apply changes. Review the package, shell, Git,
and feature-specific tasks before proceeding.

## Apply and complete the migration

```bash
chezmoi apply
```

The Ansible roles check what is already installed, so existing zsh, gh, and
Git installations are retained when they satisfy the configured version.
The workstation profile enables the pinned Git-from-source role by default;
turn off `features.gitSource` if you want to keep the distribution Git.

Provisioning may add your account to `plugdev` and `dialout` when CFS is
enabled. Log out and back in for new group membership to take effect. A login
shell change also takes effect on the next login. CFS and TeX Live remain
opt-in; provisioning does not remove existing CFS or TeX Live installations
when their features are disabled.

## If the apply cannot prompt

Run `mise run provision` directly in a terminal to enter the sudo password.
In a non-interactive environment, the runner can use an existing
`SUDO_ASKPASS` helper. If sudo is unavailable, system provisioning warns and
skips; install or enable sudo before relying on the system roles.

The old standalone Git build script is no longer present. Update its pinned
version and checksum in `home/.chezmoidata/tools.yaml`, then apply or run
`mise run provision --tags git_source`. See [Install a newer Git from
source](install-git-from-source.md).
