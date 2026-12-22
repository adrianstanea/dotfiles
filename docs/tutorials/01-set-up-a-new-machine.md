# Tutorial 1: Set up a new machine

In this tutorial you bootstrap a fresh Linux or WSL2 machine from nothing to a working environment, then check each part. At the end you will have zsh with the managed configuration, the CLI toolset, Git with per-directory GitHub accounts, and the secret-scanning hook.

**You need:** a Linux or WSL2 distro with `git`, `curl` and `sudo`, and network access. Allow about 15 minutes; most of it is downloads.

## 1. Clone and run the installer

```bash
git clone https://github.com/adrianstanea/dotfiles.git ~/dotfiles
~/dotfiles/install
```

`install` installs chezmoi into `~/.local/bin` if it is missing, then runs `chezmoi init --apply` against this checkout **without asking questions**. Every feature takes its default (see [feature flags](../reference/configuration.md#feature-flags)).

You will see Ansible and the user-level installers report as they run. For
example:

```text
Installing mise 2026.12.15 (was not installed)...
PLAY [Provision this machine] **************************************************
mise ████████████████ 37/37 · installed 37 tools in 61.4s
```

> If you would rather answer the feature questions yourself, run `chezmoi --source ~/dotfiles init` instead, then `chezmoi diff` and `chezmoi apply`.

Ansible asks for your sudo password once for system packages, the login shell,
and any enabled system-level features. Git-from-source is enabled by default
on workstations; CFS and TeX Live are opt-in.

## 2. Start a login shell

Ansible made zsh your login shell. That takes effect at your next login:

- **WSL2:** in PowerShell, run `wsl --shutdown`, then open the distro again.
- **Linux desktop:** log out and back in, or open a new terminal window.

A new terminal now shows a system-info banner (fastfetch), and below it the starship prompt:

```text
~/dotfiles main
❯
```

## 3. Check that the tools are there

```bash
mise ls
```

Every tool from `~/.config/mise/config.toml` and `conf.d/` appears with a version. Spot-check a few:

```bash
node -v          # Node LTS, managed by mise
ll               # eza: long listing with git status
tldr tar         # example-based help
```

## 4. Log in to GitHub

The dotfiles pick a GitHub account by directory (see [GitHub accounts](../explanation/github-accounts.md)). Log every configured account into gh once:

```bash
gh-accounts-login
```

For each account, pick **that** account in the browser and answer **No** to "Authenticate Git with your GitHub credentials?". The dotfiles' own credential helper handles Git.

Then check which account a directory uses:

```bash
cd ~/dotfiles
gh-whoami
```

```text
account:  adrianstanea
rule:     owner adrianstanea
identity: adrianstanea <adrianstanea1@gmail.com>
gh:       GH_TOKEN for adrianstanea
```

`~/dotfiles` is not in any configured tree, so the **owner** of its `origin` remote decides. Clones under `~/git-repos/adrianstanea/` would show `rule: dir ...` instead.

## 5. Fill in machine-local settings (optional)

chezmoi created three untracked templates. Put anything that must not be committed in them:

| File | For |
| --- | --- |
| `~/.zshrc.secrets` | API keys and tokens (`export FOO=...`), mode 600 |
| `~/.config/zsh/local.zsh` | Shell settings for this machine only |
| `~/.gitconfig.local` | Git settings for this machine only, such as `safe.directory` |

See [Keep machine-local settings and secrets](../how-to/machine-local-settings.md).

## 6. Confirm the secret-scanning hook

```bash
cd ~/dotfiles
prek run --all-files
```

```text
Detect hardcoded secrets.................................................Passed
```

## What you have now

- zsh with Oh My Zsh, autosuggestions, syntax highlighting, fzf and fzf-tab
- CLI tools managed by mise, from Node (replacing nvm) to the security scanners
- Git with delta diffs, difftastic and per-directory GitHub identities
- Neovim, uv, bun, Pixi, the Copilot CLI and cim (also from mise), and gh
- A secret scan on every commit in every repository, and an `rm` guard that won't let `rm -rf` wipe `~/git-repos` or unpushed work ([details](../how-to/guard-against-accidental-deletion.md))

**Next:** [A tour of the shell](02-tour-of-the-shell.md) shows how to use all of this day to day.
