# Environment variables

## Switches

| Variable | Effect | Set it in |
| --- | --- | --- |
| `DOTFILES_NO_GREETING=1` | No fastfetch banner | `~/.config/zsh/90-local.zsh` (or `touch ~/.hushlogin`) |
| `DOTFILES_NO_ZSH_EXEC=1` | Dev containers: interactive bash doesn't `exec zsh` | the environment before starting bash |
| `RM_GUARD=off` | The rm guard passes everything to the real `rm` | one command: `RM_GUARD=off rm -rf ...` |
| `RM_GUARD_PROTECT=a:b` | Extra protected paths for the rm guard (colon-separated, `~` allowed) | `~/.config/zsh/90-local.zsh` |
| `SKIP_GITLEAKS=1` | The global commit hook skips the secret scan | one command: `SKIP_GITLEAKS=1 git commit ...` |
| `GH_ACCOUNT_KEYRING=1` | The credential helper also tries the OS keyring | `~/.zshrc.secrets` |

## Install locations

All installers default to `~/.local`, with binaries in `~/.local/bin`.

| Variable | Used by |
| --- | --- |
| `MISE_DATA_DIR` | mise data and shims (default `~/.local/share/mise`) |
| `GH_INSTALL_PREFIX` | gh tarball fallback |
| `BUN_INSTALL` | bun global packages (default `~/.bun`) |

## GitHub

| Variable | Meaning |
| --- | --- |
| `GH_TOKEN` | Exported by `60-github.zsh` on every `cd` for the directory's account; gh uses it |
| `GH_TOKEN_<ACCOUNT>` | Explicit token for one account; `<ACCOUNT>` in upper case with non-alphanumerics as `_`, for example `GH_TOKEN_ADRIAN_STANEA_ADI` |
| `GH_ACCOUNTS_FILE` | Alternative rules file for the credential helper (default `~/.config/git/gh-accounts.tsv`) |
| `GITHUB_TOKEN` | Set from `gh auth token` while mise installs tools (avoids rate limits) |

## Shell and tools

| Variable | Default | Meaning |
| --- | --- | --- |
| `ZSH` | `~/.oh-my-zsh` | Oh My Zsh location (managed by chezmoi) |
| `ZSH_CACHE_DIR` | `~/.cache/oh-my-zsh` | Oh My Zsh cache, outside the managed `$ZSH` |
| `ZSH_THEME` | `""` with starship, otherwise `robbyrussell` | Oh My Zsh theme |
| `ZSH_CONFIG_DIR` | `~/.config/zsh` | Module directory |
| `_ZO_EXCLUDE_DIRS` | `$HOME:/tmp/*:*/.worktrees/*` | Directories zoxide never records |
| `FORGIT_NO_ALIASES` | `1` | forgit defines no short aliases |
| `EDITOR`, `VISUAL` | `nvim` | Editor for Git, jj and others |
| `BAT_THEME` | `ansi` | bat theme (`bat --list-themes`) |
| `MANPAGER`, `MANROFFOPT` | bat | Coloured man pages |
| `FZF_DEFAULT_COMMAND`, `FZF_CTRL_T_COMMAND`, `FZF_ALT_C_COMMAND`, `FZF_CTRL_T_OPTS` | fd / bat | fzf sources and preview |

## SDKs

Read by the activation commands in `50-environments.zsh`; set them to use another location.

| Variable | Default |
| --- | --- |
| `CFS_HOME` | newest `~/analog/cfs/<version>` |
| `ZEPHYR_BASE` | `~/analog/cfs/1.1.0/SDK/zephyr/zephyr` |
| `ZEPHYR_SDK_INSTALL_DIR` | `~/analog/cfs/1.1.0/Tools/zephyr-sdk` |
| `MAXIM_PATH` / `MAXIM_LIBRARIES` | `~/MaximSDK` / `$MAXIM_PATH/Libraries` |
| `UROS_WS` | `~/git-repos/Adrian-Stanea/ROS2/micro-ros/` |
| `ADI_ROS2` | `~/git-repos/adi-innersource/ros2_ws/src/adi_ros2` |

## Corporate CA bundle

When `/usr/local/share/ca-certificates/nscacert_combined.crt` exists, `40-tools.zsh` points these at it: `REQUESTS_CA_BUNDLE`, `PIP_CERT`, `SSL_CERT_FILE`, `SSL_CERT_DIR`, `CURL_CA_BUNDLE`, `GIT_SSL_CAINFO`, `NODE_EXTRA_CA_CERTS`, `AWS_CA_BUNDLE`, `CARGO_HTTP_CAINFO`, `HTTPLIB2_CA_CERTS`, `WEBSOCKET_CLIENT_CA_BUNDLE`, `RUBY_SSL_CERT_FILE`.
