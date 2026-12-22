# Use these dotfiles in a VS Code dev container

VS Code can clone and install a dotfiles repository into every dev container it creates. Project repositories need no changes.

## Configure VS Code once

In VS Code **user** settings (Remote › Containers › Dotfiles), set:

| Setting | Value |
| --- | --- |
| `dotfiles.repository` | `adrianstanea/dotfiles` (or the full HTTPS URL) |
| `dotfiles.targetPath` | `~/dotfiles` |
| `dotfiles.installCommand` | `install` |

Rebuild the container. VS Code clones the repository and runs `install`, which bootstraps chezmoi and applies with default answers.

## What happens inside the container

- Everything that installs into `~/.local` works without sudo: mise and its tools, fastfetch, the gh fallback tarball, uv, bun and the Copilot CLI.
- `run_once_after_92-set-devcontainer-shell.sh.tmpl` makes new VS Code terminals open in zsh straight away. It adds a marked block to `~/.bashrc` that `exec`s zsh in interactive bash, and writes `terminal.integrated.defaultProfile.linux = zsh` if no machine settings exist yet.
- The fastfetch greeting is skipped in VS Code terminals (`TERM_PROGRAM=vscode`).
- The host's directory trees don't exist in the container, so GitHub accounts are picked by **repository owner**, then the default. See [GitHub accounts](../explanation/github-accounts.md#containers).

## Give the container GitHub tokens

Use one of these:

- **Mount gh's config** (for example in a `compose.local.yml`): `~/.config/gh:/home/<user>/.config/gh`. The helper reads tokens from the mounted `hosts.yml`.
- **Do nothing**: the helper falls back to VS Code's forwarded host credential helper for the resolved account.
- **Plain `docker run`**: pass `-e GH_TOKEN_<ACCOUNT>=...` (account in upper case, other characters as `_`, for example `GH_TOKEN_ADRIAN_STANEA_ADI`).

## Stay in bash for one terminal

```bash
DOTFILES_NO_ZSH_EXEC=1 bash
```

## Speed up container builds

Disable what you don't need in the container before the first apply, for example with `features.gitSource = false` (building Git from source is slow). See [Turn features on or off](toggle-features.md).
