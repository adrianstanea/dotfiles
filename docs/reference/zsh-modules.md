# Zsh modules

`~/.zshrc` sources every `~/.config/zsh/*.zsh` file in name order. Each file has one concern. The [shell startup explanation](../explanation/shell-startup.md) covers why it is structured this way.

| File | Tracked | Contents |
| --- | --- | --- |
| `00-options.zsh` | yes | Helpers and options |
| `10-paths.zsh` | yes | `PATH`, `MANPATH`, `INFOPATH` |
| `20-oh-my-zsh.zsh` | yes | Theme and plugins, then Oh My Zsh |
| `30-completion.zsh` | yes | uv completions |
| `40-tools.zsh` | yes | Neovim, bun, corporate CA bundle, `git-clone-sub` |
| `45-cli-tools.zsh` | yes | mise, direnv, zoxide, atuin, eza, bat, fd/fzf, yazi, starship |
| `50-environments.zsh` | yes | SDK activation commands |
| `60-github.zsh` | yes | Per-directory `GH_TOKEN` and account commands |
| `90-local.zsh` | **no** | Sources `~/.zshrc.secrets` (and, by convention, `local.zsh`); create it per machine |
| `95-greeting.zsh` | yes | fastfetch banner |
| `local.zsh` | **no** | Machine-local overrides |

**Load order of the untracked files.** The loop in `~/.zshrc` sources every `*.zsh`, and names sort digits first, so `local.zsh` is sourced **last**, after `95-greeting.zsh`. A `90-local.zsh` that also sources `local.zsh` loads it a second time, earlier, so keep `local.zsh` safe to source twice. Anything that must take effect before the greeting (for example `DOTFILES_NO_GREETING`) belongs in `90-local.zsh` itself.

## `00-options.zsh`

| Name | Kind | Purpose |
| --- | --- | --- |
| `ZSH_CONFIG_DIR` | variable | `~/.config/zsh` |
| `zsh_source_if_file FILE` | function | `source` when readable |
| `zsh_add_path DIR...` | function | Prepend existing directories to `path` (later arguments end up first) |
| `typeset -U path fpath` | option | No duplicate entries |
| `setopt RM_STAR_WAIT` | option | `rm *` waits 10 s before asking for confirmation |

## `10-paths.zsh`

Prepends, when they exist: `~/bin`, `~/.local/share/mise/shims`, `~/.local/bin`, `/usr/local/bin` and the TeX Live bin directory (`~/.local/texlive/2026`, or an older system-wide 2025). The resulting order is TeX Live, `/usr/local/bin`, `~/.local/bin`, the mise shims, `~/bin`, then the system path. It also adds the TeX Live man and info directories, and exports `_ZO_EXCLUDE_DIRS` so zoxide skips `$HOME`, `/tmp` and worktrees.

## `20-oh-my-zsh.zsh`

- `ZSH=~/.oh-my-zsh`, deployed by chezmoi at a pinned commit; automatic updates are off and `ZSH_CACHE_DIR` is `~/.cache/oh-my-zsh`. `ZSH_THEME` is `""` when starship is installed, otherwise `robbyrussell` (override with `ZSH_THEME`).
- `plugins=(git sudo fancy-ctrl-z fzf fzf-tab fzf-zsh-plugin forgit you-should-use zsh-autosuggestions zsh-syntax-highlighting)`. `fzf-tab` loads before the plugins that wrap widgets, and `zsh-syntax-highlighting` loads last.
- `FORGIT_NO_ALIASES=1` leaves the short aliases to the `git` plugin; run forgit as `git forgit <command>`.
- Adds `~/.zfunc` to `fpath` (put custom `_command` files there) before Oh My Zsh runs `compinit`.

## `30-completion.zsh`

Loads the `uv` and `uvx` completions. Runs `compinit` only when Oh My Zsh did not.

## `40-tools.zsh`

| Name | Purpose |
| --- | --- |
| `BUN_INSTALL` | `~/.bun`; its `bin` (where `bun add -g` installs) is added to `PATH` |
| `vim`, `vi`, `EDITOR`, `VISUAL` | Neovim, when installed |
| `zsh_setup_ca` | If `/usr/local/share/ca-certificates/nscacert_combined.crt` exists (corporate proxy), points `REQUESTS_CA_BUNDLE`, `PIP_CERT`, `SSL_CERT_FILE`, `CURL_CA_BUNDLE`, `GIT_SSL_CAINFO`, `NODE_EXTRA_CA_CERTS`, `AWS_CA_BUNDLE`, `CARGO_HTTP_CAINFO` and others at it |
| `git-clone-sub URL DIR... [--branch B]` | Partial, sparse clone of one or more subdirectories, with history rewritten by `git-filter-repo` and the original kept as the `upstream` promisor remote. Needs `git-filter-repo` |

## `45-cli-tools.zsh`

Each block runs only if its command exists.

| Tool | Sets up |
| --- | --- |
| mise | `eval "$(mise activate zsh)"` |
| direnv | `eval "$(direnv hook zsh)"` |
| zoxide | `z`, `zi` |
| atuin | Ctrl-R widget (`--disable-up-arrow`) |
| eza | `ls`, `ll`, `la`, `lt` |
| bat | `BAT_THEME=ansi` (unless set), `MANPAGER`, `MANROFFOPT` |
| fd | `FZF_DEFAULT_COMMAND`, `FZF_CTRL_T_COMMAND`, `FZF_ALT_C_COMMAND` (hidden files, no `.git`) |
| bat + fzf | `FZF_CTRL_T_OPTS` preview |
| yazi | `y` function |
| starship | `eval "$(starship init zsh)"` (last) |

## `50-environments.zsh`

`setup_ROS2`, `setup_zephyr`, `setup_CFS` and `setup_MAXIM_SDK`, with the aliases `ros2-env`, `zephyr-env`, `cfs-env` and `maxim-env`. See [Activate SDK environments](../how-to/activate-sdk-environments.md).

## `60-github.zsh`

| Name | Purpose |
| --- | --- |
| `zsh_gh_account_sync` | `chpwd` hook: exports `GH_TOKEN` for the account that owns `$PWD` (cached per account) |
| `gh-whoami [dir]` | Account, matching rule, commit identity and gh token source |
| `gh-accounts-login` | `gh auth login --insecure-storage` for every configured account that has no token yet |

## `95-greeting.zsh`

Runs `fastfetch` only when every condition holds: interactive, stdout is a TTY, fastfetch is installed, `SHLVL` ≤ 1, `DOTFILES_NO_GREETING` unset, no `~/.hushlogin`, not inside tmux, screen, zellij or Emacs, `TERM_PROGRAM` ≠ `vscode`, and `CLAUDECODE` and `SSH_ORIGINAL_COMMAND` unset.
