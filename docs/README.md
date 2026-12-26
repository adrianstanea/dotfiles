# Dotfiles documentation

Read it online at <https://adrianstanea.github.io/dotfiles/>, or locally with `mise run docs`.

This is the central reference for this environment: what is installed, how it is configured, and how to get the most out of it. The docs follow the [Diátaxis](https://diataxis.fr) framework, so each page has one job:

| | **Learning** (study) | **Working** (doing) |
| --- | --- | --- |
| **Practical** | [Tutorials](#tutorials): guided lessons, start here | [How-to guides](#how-to-guides): recipes for specific tasks |
| **Theoretical** | [Explanation](#explanation): why things are built this way | [Reference](#reference): facts to look up |

New to this setup? Do the tutorials in order, then keep the [cheat sheet](reference/keybindings-and-aliases.md) open for a week.

## Tutorials

Lessons you follow from start to finish. Each takes 15–30 minutes.

1. [Set up a new machine](tutorials/01-set-up-a-new-machine.md): bootstrap WSL2/Linux or a dev container and check that everything works.
2. [A tour of the shell](tutorials/02-tour-of-the-shell.md): navigation, history, finding files, the prompt and help pages.
3. [Everyday Git](tutorials/03-everyday-git.md): delta diffs, lazygit, difftastic, per-directory GitHub accounts and a first look at jj.
4. [Change your dotfiles safely](tutorials/04-change-your-dotfiles.md): the edit → diff → apply → commit loop with chezmoi.
5. [Work in a project with zellij, Neovim and yazi](tutorials/05-work-in-zellij-yazi-nvim.md): one workspace per project, one set of movement keys.

## How-to guides

Short recipes for when you already know what you want.

**Dotfiles and machines**
- [Choose a profile and compose features](how-to/toggle-features.md)
- [Keep machine-local settings and secrets](how-to/machine-local-settings.md)
- [Use these dotfiles in a VS Code dev container](how-to/use-in-dev-containers.md)
- [Install a newer Git from source](how-to/install-git-from-source.md)
- [Prepare an existing machine for Ansible provisioning](how-to/migrate-to-ansible.md)

**Tools**
- [Develop in Neovim: C++, Python, Rust, YAML, Docker, Bash](how-to/develop-in-neovim.md)
- [Add, upgrade or remove a CLI tool](how-to/manage-cli-tools.md)
- [Pin tool versions per project](how-to/per-project-tool-versions.md)
- [Customize the prompt and the greeting](how-to/customize-prompt-and-greeting.md)

**GitHub and Git**
- [Add a GitHub account or directory tree](how-to/manage-github-accounts.md)
- [Use jj in an existing Git repository](how-to/use-jj.md)
- [Write commits that pass the commit policy](how-to/write-commit-messages.md)

**Safety and security**
- [Guard against accidental deletion](how-to/guard-against-accidental-deletion.md)
- [Scan for security issues](how-to/scan-for-security-issues.md)

**Embedded and SDKs**
- [Activate ROS 2, Zephyr, CodeFusion Studio or the Maxim SDK](how-to/activate-sdk-environments.md)
- [Debug ADI boards from WSL with CodeFusion Studio and Claude Code](how-to/debug-adi-boards-from-wsl.md)

**Maintenance**
- [Reclaim disk space on WSL2](how-to/reclaim-wsl-disk-space.md)
- [Troubleshoot common problems](how-to/troubleshooting.md)
- [Build and preview these docs](how-to/build-the-docs.md)
- [Test the dotfiles](how-to/test-the-dotfiles.md): render, lint and bats checks, locally and in CI
- [Contribute to the dotfiles](how-to/contribute.md): checks, focused changes and container testing

## Reference

Exact facts, organized like the repository.

- [Keybindings and aliases cheat sheet](reference/keybindings-and-aliases.md)
- [Tool choices](reference/tool-choices.md): what I use, what I am trying and what I like best
- [Neovim cheat sheet and language support](reference/neovim.md)
- [CLI tools](reference/cli-tools.md): every installed tool, its config file and where to learn more
- [Repository layout](reference/repository-layout.md): source files and the target files they produce
- [Feature flags and data files](reference/configuration.md): `chezmoi.toml` features and `.chezmoidata/`
- [chezmoi scripts](reference/chezmoi-scripts.md): every installer, when it runs and what it gates on
- [Zsh modules](reference/zsh-modules.md): each `~/.config/zsh/*.zsh` file, its functions and variables
- [Git configuration](reference/git.md): gitconfig, aliases and the credential helper
- [Environment variables](reference/environment-variables.md): switches and overrides
- [`wsl-cleanup`](reference/wsl-cleanup.md): tasks and options

## Explanation

Background reading: the reasoning behind the design.

- [How chezmoi manages this repository](explanation/chezmoi-model.md)
- [How the dotfiles fit together](explanation/architecture.md)
- [How the shell starts up](explanation/shell-startup.md)
- [Why mise manages the CLI tools](explanation/tool-management.md)
- [Why Neovim is set up this way](explanation/neovim-setup.md)
- [GitHub accounts per directory](explanation/github-accounts.md)
- [Security model: secrets, downloads and deletion](explanation/security-model.md)

## Keeping these docs current

When you change behavior, update the matching **reference** page in the same commit. Reference pages mirror the code, so they are the ones that go stale. Tutorials and explanations rarely need edits.
