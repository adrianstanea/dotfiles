# Keep machine-local settings and secrets

Some settings belong to one machine only, and secrets must never be committed. Three untracked files are created once, as comment-only templates, by `run_once_after_90-create-local-settings.sh`. chezmoi never manages or overwrites them, and `.gitignore` plus `.chezmoiignore` keep them out of the repository.

| File | Loaded by | Use it for |
| --- | --- | --- |
| `~/.zshrc.secrets` (mode 600) | `~/.config/zsh/90-local.zsh` | Tokens and API keys |
| `~/.config/zsh/local.zsh` | The `~/.zshrc` loop, last | Shell settings for this machine |
| `~/.gitconfig.local` | `~/.gitconfig` (included last) | Git settings for this machine |

> `~/.config/zsh/90-local.zsh` is itself machine-local and untracked. Create it on each machine if it is missing:
>
> ```zsh
> # ~/.config/zsh/90-local.zsh
> zsh_source_if_file "$HOME/.zshrc.secrets"
> # export DOTFILES_NO_GREETING=1   # switches the greeting reads must be set here
> ```
>
> `local.zsh` doesn't need sourcing here: the `~/.zshrc` loop picks it up by itself, last. See [load order](../reference/zsh-modules.md).

## Add a secret

```bash
$EDITOR ~/.zshrc.secrets
```

```zsh
export CLOUDSMITH_API_KEY="..."
```

Open a new terminal. Never put the value anywhere under the repository, not even temporarily: the pre-commit hook and CI will reject it, but it would still be in your local history.

GitHub tokens don't go here. gh stores them (`gh-accounts-login`); see [GitHub accounts](manage-github-accounts.md).

## Override shell behavior on one machine

`local.zsh` is sourced after all the shared modules, so its aliases and variables win:

```zsh
# ~/.config/zsh/local.zsh
export BAT_THEME="Monokai Extended"
alias ls='ls --color=auto'             # keep GNU ls here
```

## Mark a repository as safe for Git

```ini
# ~/.gitconfig.local
[safe]
	directory = /mnt/c/Users/you/project
```

## Change the default GitHub account on one machine

Set this in `~/.config/chezmoi/chezmoi.toml`, at top level:

```toml
[data]
githubDefault = "adrianstanea"
```

Then run `chezmoi apply`. Directory and owner rules still take precedence.
