# Troubleshoot common problems

## chezmoi wants to overwrite a file I changed

```text
.zshrc has changed since chezmoi last wrote it?
```

Someone (often an installer) edited the target directly. Look at the difference first:

```bash
chezmoi diff ~/.zshrc
```

- If the change is worth keeping, move it into the source (`chezmoi add ~/.zshrc` for plain files, or edit the template by hand), or into a [machine-local file](machine-local-settings.md).
- If it isn't (for example a redundant `export PATH=...` line added by an installer), overwrite it with `chezmoi apply --force ~/.zshrc`.

## A command is "not found" after installing

- **Open a new terminal.** PATH, mise activation and aliases load at shell start. `exec zsh` reloads in place.
- **Scripts and `zsh -c`** don't read `~/.zshrc`. Use the full path, or `mise exec -- <tool>`, or add `~/.local/share/mise/shims` and `~/.local/bin` to `PATH` in that context.
- Check the tool is installed: `mise ls`, or `mise install` if one is missing.

## `mise install` fails or is rate-limited

GitHub allows 60 anonymous API requests per hour. Log in with `gh auth login`, then re-run `chezmoi apply` or `GITHUB_TOKEN=$(gh auth token) mise install`. `mise doctor` reports configuration problems. It warns "mise is not activated" when run from a non-interactive shell; that is expected.

## Shell startup is slow

Measure first:

```bash
hyperfine -N --warmup 3 'zsh -i -c exit'
```

On the reference WSL2 machine a shell takes about 1.1 s. Oh My Zsh with its plugins, `compinit` and the uv completions account for most of it, and all CLI tool hooks together for about 70 ms. To find your own hot spot, add `zmodload zsh/zprof` at the top of `~/.zshrc` and `zprof` at the bottom, then open a shell.

## `can't change option: zle` messages

These come from Oh My Zsh plugins when zsh runs with `-i` but without a terminal (scripts, agents). They are harmless. Real terminals don't show them.

## `git diff` shows plain output, not delta

The pager falls back to `less` when `delta` is not on `PATH`. Run `command -v delta`. In GUI tools that start Git with a minimal `PATH`, make sure `~/.local/share/mise/shims` is on `PATH`.

## Ctrl-R opens fzf instead of atuin

atuin binds Ctrl-R in `45-cli-tools.zsh`, after Oh My Zsh. If you see fzf's history widget, atuin isn't installed (`mise ls atuin`) or another file rebinds the key later. Run `bindkey '^R'` to see what is bound.

## Node or npm packages vanished after moving from nvm

Global npm packages belonged to nvm's Node. Reinstall them under mise's Node with `npm i -g <pkg>`, then delete `~/.nvm` when you're satisfied.

## Git uses the wrong GitHub account

```bash
gh-whoami
```

This shows which rule matched. Check the trees in `home/.chezmoidata/github.yaml` (the longest match wins), and log in to missing accounts with `gh-accounts-login`. See [GitHub accounts](../explanation/github-accounts.md).

## `git push` fails with "could not read Username"

The credential helper found no token. It reads gh's `~/.config/gh/hosts.yml` and skips the OS keyring, so an account that `gh auth status` shows as `(keyring)` is logged in for gh but not for git. Scripts and agent shells have no terminal to prompt on, so they fail with this message.

For one command:

```bash
GH_ACCOUNT_KEYRING=1 git push
```

To fix it for good, either export `GH_ACCOUNT_KEYRING=1` in `~/.zshrc.secrets`, which needs an unlocked keyring, or log in again with the token stored in the file. This keeps the token in plain text:

```bash
env -u GH_TOKEN -u GITHUB_TOKEN gh auth login --hostname github.com --git-protocol https --web --insecure-storage
```

## The login shell is still bash

`chsh` takes effect at the next login. In WSL, run `wsl --shutdown` from PowerShell and reopen. In dev containers, see [Use in dev containers](use-in-dev-containers.md).

## Neovim shows an error

Copy the messages right after the error appears, then paste them where you need them:

```vim
:redir @+ | silent messages | redir END
```

| Symptom | Fix |
| --- | --- |
| No highlighting in one language | `:TSInstallAll`; needs the `tree-sitter` CLI and a C compiler |
| No completion or diagnostics | `:checkhealth vim.lsp`; the server is enabled only if its program is on `PATH` (`devTools`, `rustTools`, `cmakeTools`) |
| `Couldn't find Astro in workspace` | Install the project's dependencies |
| clangd reports unknown flags or missing headers | See [Embedded C in Neovim](develop-in-neovim.md#embedded-c-zephyr-codefusion-studio-maxim-sdk) |
| File is not formatted on save | `:ConformInfo`; C and C++ need a `.clang-format` |
| A plugin broke after an update | `git checkout` the previous `lazy-lock.json` in the dotfiles, `chezmoi apply`, `:Lazy restore` |

Logs are in `~/.local/state/nvim/` (`lsp.log`, `nvim.log`).
