# dotfiles

My personal dotfiles configuration, inspired by ThePrimeagen's setup.

## Setup with chezmoi

Git must already be available to clone this repository. The repository's root `install` script installs chezmoi into `~/.local/bin` if needed, then initializes and applies this existing clone without prompting. Git source installation is enabled by default (set `features.gitSource = false` to opt out).

### VS Code Dev Containers

In VS Code's Remote > Containers > Dotfiles settings, use:

- Repository: `https://github.com/adrianstanea/dotfiles.git`
- Target Path: `~/dotfiles`
- Install Command: `install`

The Dev Containers extension clones the repository and invokes `install`; the script reuses that checkout rather than cloning again. Feature choices already stored in chezmoi's local config are preserved. On first setup, the defaults keep optional features and their dependencies disabled.

For a manual setup, install chezmoi using its [official installation instructions](https://www.chezmoi.io/install/), then initialize this local checkout:

Review the proposed changes, then apply them:

```bash
chezmoi --source "$HOME/dotfiles" init
chezmoi diff
chezmoi apply
```

During interactive initialization, choose whether to build the latest stable Git release from source, install Analog Devices CodeFusion Studio, install Ghostty/Zsh/unzip, or enable Ghostty's graphical-session systemd service. Stow is no longer required.

To change feature selection later, edit `~/.config/chezmoi/chezmoi.toml` or run `chezmoi edit-config`, then run `chezmoi diff` followed by `chezmoi apply`. Git source installation is on by default; package installation and Ghostty service activation are opt-in. The Ghostty, Zsh, and unzip package features currently support Arch Linux with pacman only. Disabling a package feature does not uninstall its package; disabling Ghostty service activation does not disable an already-enabled service. Disabling Git source installation stops future builds but does not remove installed system packages or `/usr/local/bin/git`.

### Installing the latest Git from source

`scripts/install-git-from-source` is standalone: it needs only bash, a working `git`, `sudo` (or root) and network access, not chezmoi or the rest of this repo.

```bash
git clone https://github.com/adrianstanea/dotfiles.git ~/dotfiles
~/dotfiles/scripts/install-git-from-source              # latest stable into /usr/local
~/dotfiles/scripts/install-git-from-source --version 2.50.1 --prefix ~/.local
```

It installs build dependencies with apt, dnf, pacman or zypper (skip with `--no-deps`), resolves the latest stable `vX.Y.Z` upstream tag, and builds only if `<prefix>/bin/git` is missing or a different version (override with `--force`). If `cargo` is missing it installs Rust with the official rustup installer (Git builds Rust code by default); pass `--no-rust` to skip that. See `--help` for all options.

With chezmoi, enabling `features.gitSource` runs the same script after each `chezmoi apply`.

### AI tooling

Versions and tool lists live in `home/.chezmoidata/tools.yaml`; editing that file re-runs the matching script on the next `chezmoi apply`.

- **GitHub CLI** (`gh.minVersion`, currently 2.90.0, needed for `gh skill install`): installed or upgraded when missing or older. On apt systems it uses GitHub's official apt repository (needs sudo); dnf, pacman and zypper use their packages. If gh is still too old or sudo is unavailable, it falls back to the latest release tarball (checksum verified) in `~/.local/bin`. Set `GH_INSTALL_PREFIX` to install elsewhere. Zsh puts `~/.local/bin` ahead of `/usr/bin`, so the tarball gh wins over an older distro gh.
- **gh extensions** (`gh.extensions`, currently `github/gh-stack`): installed or upgraded after gh; skipped with a message when gh is not authenticated or offline.
- **uv tools** (`uvTools`: `name`, optional `python`, optional `spec` such as `==1.2.3`): skillevaluator (Python 3.13), pre-commit, and graphify (PyPI name `graphifyy`). Missing tools are installed and existing ones run `uv tool upgrade`.
- **GitHub Copilot CLI** (`features.copilotCli`, default on): latest standalone `copilot-linux-{x64,arm64}` release in `~/.local/bin`, checksum verified and upgraded when the latest tag differs. Set `COPILOT_INSTALL_PREFIX` to install elsewhere.

To bump a minimum or add a tool, edit `tools.yaml`, then run `chezmoi diff` and `chezmoi apply`.

### Guides and workflow

- [Quick Start](https://www.chezmoi.io/quick-start/) for initialization, preview, and apply.
- [Manage machine-to-machine differences](https://www.chezmoi.io/user-guide/manage-machine-to-machine-differences/) for templates and conditional targets.
- [Use scripts to perform actions](https://www.chezmoi.io/user-guide/use-scripts-to-perform-actions/) for script ordering, idempotence, and change-triggered actions.
- [Install packages declaratively](https://www.chezmoi.io/user-guide/advanced/install-packages-declaratively/) for feature-scoped package data and installation scripts.
- [Migrate from another dotfile manager](https://www.chezmoi.io/migrating-from-another-dotfile-manager/) for symlink-based managers.

Review `chezmoi diff` before applying changes. Use `chezmoi apply --dry-run --verbose` to preview actions; package scripts run only for enabled features, and disabling a feature does not remove its system packages.

### Managed Zsh configuration

Chezmoi manages `~/.zshrc` and all of `~/.config/zsh/*.zsh` (`00-options.zsh` through `60-github.zsh`, plus `45-cli-tools.zsh` and `95-greeting.zsh`), sourced in numeric order by the `~/.zshrc` entry point. One exception: `90-local.zsh` is intentionally **not** tracked here — it only loads machine-local secrets (`~/.zshrc.secrets`) and an untracked `local.zsh` override, so it must be created directly on each machine, never committed.

Supporting tools referenced by this configuration are installed by dedicated, idempotent scripts (each skips itself if already installed):

- `run_once_install-ohmyzsh.sh` — Oh My Zsh (unattended, `KEEP_ZSHRC=yes`) plus the `zsh-syntax-highlighting`, `zsh-autosuggestions`, `fzf-tab`, and `fzf-zsh-plugin` custom plugins.
- `run_once_install-fzf.sh` — clones `junegunn/fzf` into `~/.fzf` and runs its own installer.
- `run_onchange_install-mise.sh.tmpl` and `run_onchange_after_install-mise-tools.sh.tmpl` — the [CLI toolset](#cli-toolset-mise), including Node (replaces nvm).
- `run_once_install-bun.sh` — installs bun via its official install script.
- `run_once_before_install-zsh.sh` — installs zsh (apt, dnf, pacman, zypper or apk) before the other scripts run.
- `run_once_after_set-login-shell.sh` — makes zsh the login shell with `chsh` (adds it to `/etc/shells` if needed). Skips if zsh is already the login shell. Takes effect at the next login; in WSL run `wsl --shutdown` and reopen.
- `run_once_after_set-devcontainer-shell.sh` — dev containers only: VS Code picks the terminal shell when its server starts, so `chsh` isn't seen until a reload. This adds a marked block to `~/.bashrc` that `exec`s zsh in interactive bash (set `DOTFILES_NO_ZSH_EXEC=1` to stay in bash) and writes the VS Code remote setting `terminal.integrated.defaultProfile.linux = zsh` if that file doesn't exist yet. New terminals then open in zsh without `exec zsh`.
- `run_once_install-uv.sh` — installs [uv](https://docs.astral.sh/uv/) into `~/.local/bin` with its official install script (always on). Zsh completion for `uv` and `uvx` is loaded in `30-completion.zsh`. Upgrade with `uv self update`.
- AI tooling scripts (`run_onchange_install-gh.sh.tmpl`, `run_onchange_after_install-uv-tools.sh.tmpl`, `run_onchange_install-copilot-cli.sh.tmpl`) are described under [AI tooling](#ai-tooling).
- `run_onchange_install-fastfetch.sh.tmpl` — gated by `features.fastfetch` (default on): installs the latest [fastfetch](https://github.com/fastfetch-cli/fastfetch) release into `~/.local/bin` (sha256 checked against the GitHub release digest, no sudo). Set `FASTFETCH_INSTALL_PREFIX` to install elsewhere. To upgrade later, run `chezmoi execute-template < ~/dotfiles/home/run_onchange_install-fastfetch.sh.tmpl | bash`.
- `95-greeting.zsh` shows the fastfetch banner (config in `~/.config/fastfetch/config.jsonc`) only in top-level interactive terminals. It is skipped in nested shells (`SHLVL > 1`), tmux/screen, VS Code and Emacs terminals, Claude Code shells and non-TTY output. Turn it off with `DOTFILES_NO_GREETING=1` in `~/.config/zsh/90-local.zsh` or `touch ~/.hushlogin`.
- `run_once_install-cim.sh` — installs [Code in Motion (`cim`)](https://github.com/analogdevicesinc/cim) into `~/.local/bin` with its official install script. Always on; needs `git make tar unzip python3 python3-venv python3-pip curl` and fails with a list of what's missing. Upgrade with `cim utils update`.
- `run_once_install-nvim.sh.tmpl` — downloads the latest stable Neovim Linux x86_64 release into `/opt/nvim-linux-x86_64` (requires `sudo`; Linux only).
- `run_once_install-texlive.sh.tmpl` — gated behind the `texlive` feature (default off): downloads TeX Live (year and scheme pinned in `.chezmoidata/packages.yaml`, currently 2025/scheme-full) via the network installer. This is several GB and can take a long time; it's opt-in on purpose.
- `run_onchange_after_install-extra-packages.sh.tmpl` — gated by `features.ghostty`, `features.zsh`, and `features.unzip` (default off); installs selected packages with `pacman --needed` on Arch Linux.
- `run_onchange_after_enable-ghostty-service.sh.tmpl` — gated by `features.ghosttyService` (default off); enables the Ghostty package-provided user unit for `graphical-session.target`. It does not start the service or vendor a duplicate unit.

Ghostty's managed config selects the built-in `Zacess Dark` theme. Package installation and service enablement are separate features; enabling the service requires Ghostty to be installed and a working user systemd session.

### CLI toolset (mise)

Gated by `features.cliTools` (default on). `run_onchange_install-mise.sh.tmpl` installs [mise](https://mise.jdx.dev) into `~/.local/bin` (checked against the release `SHASUMS256.txt`). `run_onchange_after_install-mise-tools.sh.tmpl` then runs `mise install` for every tool in `home/dot_config/mise/config.toml`. It re-runs whenever that list changes and uses your `gh` login token, when available, to avoid GitHub API rate limits. Tools come from mise's aqua registry with checksum verification and live in `~/.local/share/mise`. Non-interactive shells reach them through `~/.local/share/mise/shims`. No sudo is needed, so the same setup works in dev containers.

- Add a tool: append it to `dot_config/mise/config.toml` (find names with `mise registry <tool>`), then `chezmoi apply`.
- Upgrade: `mise upgrade`. List installed tools: `mise ls`.
- Project versions: a `mise.toml`, `.nvmrc` or `.node-version` in a repo picks the Node version there.

| Tool | Use |
| --- | --- |
| [node](https://nodejs.org) (LTS) | Replaces nvm. `~/.nvm` is left on disk; remove it with `rm -rf ~/.nvm` once you're happy, and reinstall global npm packages (`npm i -g ...`). |
| [zoxide](https://github.com/ajeetdsouza/zoxide) | `z <part-of-path>` jumps to frequent directories, `zi` picks interactively. |
| [atuin](https://github.com/atuinsh/atuin) | Ctrl-R searches shell history (SQLite, local only; `atuin login` opts into encrypted sync). Config in `~/.config/atuin/config.toml`. |
| [starship](https://github.com/starship/starship) | Prompt (replaces the robbyrussell theme when installed). Config in `~/.config/starship.toml`. |
| [eza](https://github.com/eza-community/eza) | `ls`, `ll` (long + git status), `la`, `lt` (tree). |
| [bat](https://github.com/sharkdp/bat) | `cat` with highlighting; man pager and fzf Ctrl-T preview. |
| [fd](https://github.com/sharkdp/fd) | `find`; feeds fzf's Ctrl-T and Alt-C lists. |
| [lazygit](https://github.com/jesseduffield/lazygit) | Git TUI, with delta diffs. |
| [delta](https://github.com/dandavison/delta) | Pager for `git diff`/`log`/`show` and `git add -p`; falls back to `less` where delta is missing. |
| [difftastic](https://github.com/Wilfred/difftastic) | Structural diffs: `git dft` (working tree), `git dlog` (history). |
| [jj](https://github.com/jj-vcs/jj) | Jujutsu VCS; works in existing git repos (`jj git init --colocate`). Identity follows the same per-directory GitHub accounts as git. |
| [just](https://github.com/casey/just) | Project command runner (`justfile`). |
| [direnv](https://direnv.net) | Loads `.envrc` per directory (`direnv allow`). |
| [btop](https://github.com/aristocratos/btop) | Resource monitor. |
| [lazydocker](https://github.com/jesseduffield/lazydocker) | Docker/compose TUI. |
| [yazi](https://github.com/sxyazi/yazi) | File manager; `y` opens it and cds to where you quit. |
| [zellij](https://github.com/zellij-org/zellij) | Terminal multiplexer (tmux alternative). |
| [jq](https://github.com/jqlang/jq) / [yq](https://github.com/mikefarah/yq) | JSON / YAML querying. |
| [hyperfine](https://github.com/sharkdp/hyperfine) | Benchmarks, e.g. `hyperfine 'zsh -i -c exit'`. |
| [tealdeer](https://github.com/tealdeer-rs/tealdeer) | `tldr <command>` example pages. |
| [ast-grep](https://github.com/ast-grep/ast-grep) | Structural code search/rewrite; call it `ast-grep` (`sg` clashes with shadow-utils). |

Shell hooks and aliases live in `~/.config/zsh/45-cli-tools.zsh`; each is skipped when its tool is missing. Disabling `features.cliTools` stops installs but does not remove `~/.local/share/mise`.

### Local settings scaffold

`run_once_create-local-settings.sh` creates empty, comment-only templates at `~/.zshrc.secrets` (mode 600) and `~/.config/zsh/local.zsh` *only if they don't already exist* — it never overwrites or reads existing content, and the templates contain no real values. Fill in the actual secrets/overrides for each machine by hand after this runs; neither file is ever tracked by chezmoi.

### GitHub accounts per directory

The directory tree decides which GitHub account is used, for git (push/pull/clone credentials and commit identity) and for the `gh` CLI. No more `gh auth switch`. Accounts and rules live in `home/.chezmoidata/github.yaml`:

- `dirs`: trees that belong to the account (longest match wins).
- `owners`: repository owners that belong to the account, used outside those trees (e.g. `/workspaces/*` in containers).
- `default`: everything else.

The shared default remains `Adrian-Stanea_adi`. To use another default on one machine without changing the shared account rules, set `data.githubDefault` in that machine's `~/.config/chezmoi/chezmoi.toml`; for example, `data.githubDefault = "adrianstanea"`. Leave it empty to use the shared default. The same effective default is used for Git's initial identity and the credential/`gh` account fallback; matching directory and owner rules still take precedence.

Resolution order: explicit username in the URL (`https://adrianstanea@github.com/owner/repo.git`) > dir > owner > default.

How it fits together:

- `~/.gitconfig` (managed) routes `https://github.com` to `~/.local/bin/git-credential-gh-account` with `useHttpPath`, and resets inherited helpers so stale GitHub entries in `~/.git-credentials` are ignored (`store` still serves other hosts). `includeIf "gitdir:..."` and `includeIf "hasconfig:remote.*.url:..."` set `user.name`/`user.email` from `~/.config/git/accounts/<account>.gitconfig`.
- `git-credential-gh-account` reads the rules from `~/.config/git/gh-accounts.tsv` (generated) and serves tokens from, in order: `$GH_TOKEN_<ACCOUNT>` (upper-case, non-alphanumerics as `_`, e.g. `GH_TOKEN_ADRIAN_STANEA_ADI`), gh's `~/.config/gh/hosts.yml`, then system-level credential helpers such as the VS Code Dev Containers forwarder. The keyring is skipped because a locked gnome-keyring blocks gh under WSL; set `GH_ACCOUNT_KEYRING=1` to try it too.
- `~/.config/zsh/60-github.zsh` exports `GH_TOKEN` for the current tree on every `cd`, so `gh` follows the same rules.

Commands:

- `gh-accounts-login`: logs into every configured account gh doesn't know yet (`--insecure-storage`, so tokens land in `hosts.yml`). Pick the matching account in the browser and answer **No** to "Authenticate Git with your GitHub credentials?".
- `gh-whoami`: shows the account, the rule that picked it, and the commit identity for the current directory.
- `git credential-gh-account resolve|whoami [dir]`: the same from any shell.

To add a tree, append it to an account's `dirs`. To add an account, add an entry to `github.yaml` plus a one-line stub `home/dot_config/git/accounts/<account>.gitconfig.tmpl` (copy an existing one and change the name), then run `chezmoi apply` and `gh-accounts-login`.

A fresh `git clone` into a tree is covered by the dir rule on the current directory. Clone with a username in the URL to override it.

Containers:

- **VS Code Dev Containers**: set the user setting `dotfiles.repository` to `adrianstanea/dotfiles` (install command `install`), so the helper and zsh hook exist in every container. Project files don't need to know about this setup. If the project mounts `~/.config/gh` (e.g. DataX-RT's `compose.local.yml`), tokens come from the mounted `hosts.yml`; otherwise VS Code's forwarded host helper is asked for the resolved account. Host trees don't exist in the container, so owner rules and the default apply there.
- **Plain `docker run`**: mount `~/.config/gh` or pass `-e GH_TOKEN_<ACCOUNT>` variables, and install these dotfiles in the image or at start.

Machine-local Git settings (e.g. `safe.directory`) go in the untracked `~/.gitconfig.local`, which is included last.

### Secret scanning

Leaks are blocked at three layers:

1. **Commit**: a [pre-commit](https://pre-commit.com) hook runs [gitleaks](https://github.com/gitleaks/gitleaks) on staged changes and rejects the commit if it finds a secret. `run_once_after_install-repo-hooks.sh.tmpl` installs the hook in this checkout on every `chezmoi apply` machine (installing pre-commit with `uv` if needed). To install it by hand: `pre-commit install --install-hooks`.
2. **CI**: `.github/workflows/secret-scan.yml` runs gitleaks and [TruffleHog](https://github.com/trufflesecurity/trufflehog) on every push and pull request, plus a weekly full-history rescan. This catches `git commit --no-verify`.
3. **GitHub push protection**: enabled in the repository settings, so GitHub rejects pushes that contain known token formats.

`.gitleaks.toml` extends the default rules with credentials embedded in URLs (`https://oauth2:<token>@host`, `https://<token>@host`), which the defaults miss when a token has no recognizable prefix. To scan the whole history manually: `gitleaks git --log-opts=--all --redact .`.

Keep secrets out of the repo entirely: tokens belong in gh (`~/.config/gh/hosts.yml`), `~/.zshrc.secrets`, or `~/.gitconfig.local`, all of which are untracked.

### Reclaiming disk space (WSL2)

`wsl-cleanup` (installed to `~/.local/bin` by chezmoi, source in `home/dot_local/bin/executable_wsl-cleanup`) automates the periodic disk cleanup of a WSL2 distro. It is a dry run unless you pass `--apply`, never runs `sudo`, and never touches Docker data.

```bash
wsl-cleanup                      # report: free space + dry run of the safe tasks
wsl-cleanup builds venvs         # pick tasks; add --apply to delete
wsl-cleanup all --apply          # builds + venvs + caches + vscode
wsl-cleanup git-trim --repo ~/git-repos/foo --apply
wsl-cleanup top                  # largest dirs in ~ (slow)
wsl-cleanup system               # prints the sudo commands (apt, journal, chown)
wsl-cleanup compact              # prints the fstrim + Optimize-VHD steps
```

| Task | What it removes |
|---|---|
| `builds` | `build`, `_build`, `install`, `log`, `target` dirs that carry a build-system marker (`CMakeCache.txt`, `COLCON_IGNORE`, `CACHEDIR.TAG`, ...) and contain no git-tracked files |
| `venvs` | `.venv`/`venv` dirs (anything with a `pyvenv.cfg`) |
| `caches` | `.mypy_cache`, `.ruff_cache`, `.pytest_cache`, VS Code IntelliSense databases, and `~/.cache` entries for pip, uv, ccache, pre-commit, puppeteer, cpptools, node-gyp and the npm cache |
| `vscode` | Older versions of VS Code server extensions, the VSIX cache and Copilot's local code indexes |
| `git-trim` | Rewrites `--repo` clones to a single commit. Refuses repos with unpushed commits, stashes, extra worktrees or a detached HEAD |

Scanned directories default to `~/git-repos ~/code ~/tmp ~/ros2_ws ~/.claude`; override with `--root DIR`. Deleting files only frees space inside the distro: run `wsl-cleanup compact` afterwards to shrink the VHDX on Windows.

### CodeFusion Studio

When the `cfs` feature is enabled, `run_once_install-cfs.sh.tmpl` installs Analog Devices CodeFusion Studio (version pinned in `.chezmoidata/packages.yaml`) under `~/analog/cfs/<version>`. The installer requires a myAnalog account and EULA acceptance, so it cannot be downloaded automatically: the script expects `~/Downloads/CodeFusionStudio_<version>.run` to already be present (download it from the page linked in the script's own error message) and then runs the exact silent-install invocation recorded in that installer's own `InstallationLog.txt` (`install --am --al -c`).

The script does not install the bundled VS Code extension (`VSCode/cfs-ide-<version>.vsix`) automatically — install it from a VS Code terminal with `code --install-extension`, as the script's final output reminds you.

`~/.config/zsh/50-environments.zsh` defines a `cfs-env` alias (`setup_CFS`) that lazily adds `cfsutil` and the bundled toolchains (cmake, git, openocd, python, dtc, gcc, ...) to `PATH` for the current shell, following the same pattern as the existing `zephyr-env` and `maxim-env` aliases. It does not run automatically; it is a lazy toggle to avoid permanently cluttering `PATH`.

## TODO
- Setup tmux: actually use sessions
- Save my nvim setup (telescope??? + harpoon??)
- Explore fuzzy find
- Add custom scripts (tmux-sessionizer, etc.)
- Add keyboard layout customization (xkb)
- Add bin scripts for utilities