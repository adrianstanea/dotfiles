# GitHub accounts per directory

## The problem

Work and personal repositories need different GitHub accounts: different credentials for push and pull, a different commit author, and different `gh` logins. The usual workarounds (`gh auth switch`, SSH host aliases, a per-repo `git config user.email`) are easy to forget. The result is commits with the wrong email address, or a push that fails, or succeeds as the wrong user.

## The idea: the location decides

Repositories are already sorted on disk by who they belong to (`~/git-repos/adi-innersource/`, `~/git-repos/adrianstanea/`, …). So the **directory** decides the account, and everything consults the same rules:

| Consumer | Mechanism |
| --- | --- |
| Git credentials | `git-credential-gh-account`, registered for `https://github.com` with `useHttpPath` |
| Commit identity | `includeIf "gitdir:<tree>"` in `~/.gitconfig` |
| `gh` CLI | `60-github.zsh` exports `GH_TOKEN` on every `cd` |
| jj identity | `[[--scope]]` with `--when.repositories` in `~/.config/jj/config.toml` |

All four are **generated from one file**, `home/.chezmoidata/github.yaml`, so they can't disagree.

## Resolution order

1. **Username in the URL** (`https://login@github.com/...`): explicit always wins.
2. **Longest matching directory tree**: nested trees work as expected.
3. **Repository owner** (from the `origin` remote): covers clones outside the known trees, notably `/workspaces/*` in containers.
4. **Default account.**

Owner rules come before directory rules in `~/.gitconfig` so that, for identity, the directory rule (later) wins, matching the credential helper's order.

## Where tokens come from

gh already stores one token per logged-in account in `~/.config/gh/hosts.yml`. The helper asks gh for **the resolved account's** token (`gh auth token --user`), so no tokens are copied or duplicated. `gh-accounts-login` uses `--insecure-storage` deliberately: a file-based `hosts.yml` can be mounted into containers, and it never blocks on a locked gnome-keyring under WSL. The file is mode 600 in your home directory, the same protection SSH keys get.

`GH_TOKEN_<ACCOUNT>` variables come first in the lookup, so CI and plain `docker run` can inject tokens without gh.

## Containers

Host paths like `~/git-repos/...` don't exist in a dev container, so **owner rules** do the work there. If `~/.config/gh` is mounted, tokens come from it. Otherwise the helper falls through to VS Code's forwarded credential helper and asks it for the resolved account. Project repositories need no configuration either way.

## Why stale credentials are blocked

The `[credential "https://github.com"]` section starts with an empty `helper =`, which clears inherited helpers. Without that, `store` could answer first with an old token from `~/.git-credentials`, silently using the wrong account.
