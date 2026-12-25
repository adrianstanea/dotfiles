# dotfiles

My personal development environment for Linux, WSL2 and VS Code dev containers, managed with [chezmoi](https://www.chezmoi.io). Inspired by ThePrimeagen's setup.

**What you get:**
- **Shell:** zsh with Oh My Zsh, the starship prompt, atuin history and zoxide navigation.
- **CLI tools:** about 30, managed by mise and checksum verified, Node included.
- **Git:** delta and difftastic diffs, lazygit and jj, and GitHub accounts and commit identities picked automatically by directory.
- **Safety:** secret scanning on every commit, a guard that stops `rm -rf` from wiping your repos or unpushed work, and `sec-scan` for whole-project checks.
- **Also installed:** Neovim with NvChad and C++, Python, Rust, YAML, Docker and Bash support ([cheat sheet](docs/reference/neovim.md)), uv, Pixi, bun, gh, the Copilot and Dev Container CLIs, cim and embedded SDK helpers.

## Quick start

```bash
git clone https://github.com/adrianstanea/dotfiles.git ~/dotfiles
~/dotfiles/install
```

`install` bootstraps chezmoi and applies everything with default answers. To choose features interactively, run `chezmoi --source ~/dotfiles init`, then `chezmoi diff` and `chezmoi apply`.

For dev containers, set VS Code's `dotfiles.repository` to `adrianstanea/dotfiles` with install command `install`. See [the guide](docs/how-to/use-in-dev-containers.md).

## Documentation

**[adrianstanea.github.io/dotfiles](https://adrianstanea.github.io/dotfiles/)** (source in [docs/](docs/README.md), preview locally with `mise run docs`) is the central place to learn and look things up. It's organized with [Diátaxis](https://diataxis.fr):

- **Tutorials:** [set up a machine](docs/tutorials/01-set-up-a-new-machine.md), [tour the shell](docs/tutorials/02-tour-of-the-shell.md), [everyday Git](docs/tutorials/03-everyday-git.md), [change your dotfiles](docs/tutorials/04-change-your-dotfiles.md)
- **How-to guides:** [profiles and features](docs/how-to/toggle-features.md), tools, GitHub accounts, security, SDKs, troubleshooting
- **Reference:** [cheat sheet](docs/reference/keybindings-and-aliases.md), [CLI tools](docs/reference/cli-tools.md), [scripts](docs/reference/chezmoi-scripts.md), [zsh modules](docs/reference/zsh-modules.md), [feature flags](docs/reference/configuration.md) and more
- **Explanation:** how chezmoi, the shell startup, the tool management, the GitHub accounts and the security model work, and why

## TODO
- Setup tmux: actually use sessions
- Save my nvim setup (telescope??? + harpoon??)
- Explore fuzzy find
- Add custom scripts (tmux-sessionizer, etc.)
- Add keyboard layout customization (xkb)
- Add bin scripts for utilities
