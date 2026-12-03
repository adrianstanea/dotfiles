# Git configuration

`~/.gitconfig` is rendered from `home/dot_gitconfig.tmpl`. Machine-local settings go in `~/.gitconfig.local`, which is included **last** and so overrides everything here.

## Settings

| Section | Setting | Value / effect |
| --- | --- | --- |
| `[user]` | `name`, `email` | The default account's identity from `github.yaml` (overridden per directory, see below) |
| `[core]` | `editor` | `code --wait` |
| | `excludesFile` | `~/.gitignore` |
| | `pager` | delta when on `PATH`, otherwise `less` |
| `[interactive]` | `diffFilter` | `delta --color-only` when on `PATH`, otherwise `cat` |
| `[delta]` | `navigate`, `line-numbers` | `n`/`N` jump between files; line numbers shown |
| `[merge]` | `conflictStyle` | `zdiff3` (shows the common ancestor in conflicts) |
| `[diff]` | `colorMoved` | `default` (moved lines get their own colour) |
| `[credential]` | `helper` | `store` for non-GitHub hosts |
| `[credential "https://github.com"]` | `helper`, `useHttpPath` | Resets the inherited helpers, then uses `git-credential-gh-account` |
| `[includeIf "hasconfig:remote.*.url:..."]` | | Per **owner** identity (HTTPS and SSH remotes) |
| `[includeIf "gitdir:..."]` | | Per **directory** identity; comes after the owner rules, so it wins |
| `[hook "secret-scan"]` | `event`, `command` | `pre-commit` → `~/.local/bin/git-secret-scan` (gitleaks on staged changes), in every repository; only with `features.securityTools` |
| `[filter "lfs"]`, `[lfs]` | | Git LFS, plus the `xet` custom transfer agent |
| `[include]` | `path` | `~/.gitconfig.local` |

## Aliases

| Alias | Expands to |
| --- | --- |
| `git dft` | `difftool --tool=difftastic` (no prompt) |
| `git dlog` | `-c diff.external=difft log -p --ext-diff` |

Oh My Zsh's git plugin adds shell aliases on top (`gst`, `gco`, …); see the [cheat sheet](keybindings-and-aliases.md).

## Generated files

| File | From | Contents |
| --- | --- | --- |
| `~/.config/git/accounts/<account>.gitconfig` | `.chezmoitemplates/git-account.tmpl` | `[user] name/email` for one account |
| `~/.config/git/gh-accounts.tsv` | `dot_config/git/gh-accounts.tsv.tmpl` | `kind<TAB>key<TAB>account` rows: `default`, `dir`, `owner` |
| `~/.config/jj/config.toml` | `dot_config/jj/config.toml.tmpl` | jj `user` plus one `[[--scope]]` per account with `dirs` |

## `git-credential-gh-account`

Installed in `~/.local/bin`. Git calls it as a credential helper; you can also call it directly.

| Command | Prints |
| --- | --- |
| `get` / `store` / `erase` | Credential protocol (called by Git) |
| `resolve [dir]` | The account for `dir` (default `$PWD`) |
| `token <account>` | That account's token |
| `accounts` | All configured accounts |
| `whoami [dir]` | Account, matching rule and identity |

**Account resolution:** username in the URL › longest matching `dir` › repository `owner` (from `origin`) › `default`.

**Token sources, in order:** `$GH_TOKEN_<ACCOUNT>` › gh's `~/.config/gh/hosts.yml` (`gh auth token --user`) › system-level credential helpers (for example the VS Code Dev Containers forwarder). The OS keyring is skipped because a locked gnome-keyring blocks under WSL; set `GH_ACCOUNT_KEYRING=1` to include it.
