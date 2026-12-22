# CLI tools

Every tool in the environment: where it comes from, where it is configured, and where to learn it properly.

## Managed by mise

Declared in `home/dot_config/mise/config.toml` and installed into `~/.local/share/mise` ([how to add one](../how-to/manage-cli-tools.md)). Versions are `latest` at install time; `mise upgrade` moves them forward.

| Tool | Command | What for | Config (source → target) | Learn |
| --- | --- | --- | --- | --- |
| [node](https://nodejs.org) | `node`, `npm`, `npx` | JavaScript runtime, LTS (replaces nvm) | `.nvmrc` / `mise.toml` per project | [mise Node docs](https://mise.jdx.dev/lang/node.html) |
| [Dev Container CLI](https://github.com/devcontainers/cli) | `devcontainer` | Build, run and inspect Dev Containers outside VS Code | `dot_config/mise/config.toml` → `~/.config/mise/config.toml` | [CLI reference](https://github.com/devcontainers/cli/blob/main/docs/specs/devcontainer-reference.md) |
| [zoxide](https://github.com/ajeetdsouza/zoxide) | `z`, `zi` | Directory jumping by frecency | none | [README](https://github.com/ajeetdsouza/zoxide#getting-started) |
| [atuin](https://github.com/atuinsh/atuin) | Ctrl-R, `atuin` | SQLite shell history, optional E2E sync | `dot_config/atuin/config.toml` → `~/.config/atuin/config.toml` | [docs](https://docs.atuin.sh) |
| [starship](https://github.com/starship/starship) | prompt | Fast, informative prompt | `dot_config/starship.toml` → `~/.config/starship.toml` | [config reference](https://starship.rs/config/) |
| [eza](https://github.com/eza-community/eza) | `ls`, `ll`, `la`, `lt` | `ls` with git status and trees | aliases in `45-cli-tools.zsh` | [README](https://github.com/eza-community/eza#command-line-options) |
| [bat](https://github.com/sharkdp/bat) | `bat`, man pager | `cat` with syntax highlighting | `BAT_THEME` (default `ansi`) | [README](https://github.com/sharkdp/bat#how-to-use) |
| [fd](https://github.com/sharkdp/fd) | `fd` | Fast `find`; feeds fzf | `FZF_*_COMMAND` in `45-cli-tools.zsh` | [README](https://github.com/sharkdp/fd#how-to-use) |
| [lazygit](https://github.com/jesseduffield/lazygit) | `lazygit` | Git TUI | `dot_config/lazygit/config.yml` | [docs](https://github.com/jesseduffield/lazygit/tree/master/docs), [video](https://www.youtube.com/watch?v=CPLdltN7wgE) |
| [delta](https://github.com/dandavison/delta) | git pager | Syntax-highlighted diffs | `[delta]` in `dot_gitconfig.tmpl` | [manual](https://dandavison.github.io/delta/) |
| [difftastic](https://github.com/Wilfred/difftastic) | `difft`, `git dft`, `git dlog` | Structural diffs | `[difftool "difftastic"]` in `dot_gitconfig.tmpl` | [manual](https://difftastic.wilfred.me.uk) |
| [jj](https://github.com/jj-vcs/jj) | `jj` | Jujutsu VCS on Git repos | `dot_config/jj/config.toml.tmpl` → `~/.config/jj/config.toml` | [tutorial](https://jj-vcs.github.io/jj/latest/tutorial/) |
| [just](https://github.com/casey/just) | `just` | Project command runner | `justfile` per project | [manual](https://just.systems/man/en/) |
| [direnv](https://direnv.net) | `direnv` | Per-directory env (`.envrc`) | hook in `45-cli-tools.zsh` | [docs](https://direnv.net/man/direnv-stdlib.1.html) |
| [btop](https://github.com/aristocratos/btop) | `btop` | Resource monitor | `~/.config/btop` (written by btop) | [README](https://github.com/aristocratos/btop#usage) |
| [lazydocker](https://github.com/jesseduffield/lazydocker) | `lazydocker` | Docker/compose TUI | none | [README](https://github.com/jesseduffield/lazydocker#usage) |
| [yazi](https://github.com/sxyazi/yazi) | `y`, `yazi` | Terminal file manager | `~/.config/yazi` (optional) | [docs](https://yazi-rs.github.io/docs/quick-start) |
| [zellij](https://github.com/zellij-org/zellij) | `zellij` | Terminal multiplexer | `~/.config/zellij` (optional) | [docs](https://zellij.dev/documentation/) |
| [jq](https://github.com/jqlang/jq) | `jq` | Query and transform JSON | none | [manual](https://jqlang.org/manual/) |
| [yq](https://github.com/mikefarah/yq) | `yq` | Query and transform YAML/TOML/XML | none | [docs](https://mikefarah.gitbook.io/yq) |
| [hyperfine](https://github.com/sharkdp/hyperfine) | `hyperfine` | Command benchmarking | none | [README](https://github.com/sharkdp/hyperfine#usage) |
| [tealdeer](https://github.com/tealdeer-rs/tealdeer) | `tldr` | Example-based help pages | cache updated on install | [tldr pages](https://tldr.sh) |
| [ast-grep](https://github.com/ast-grep/ast-grep) | `ast-grep` | Structural code search and rewrite | `sgconfig.yml` per project | [guide](https://ast-grep.github.io/guide/quick-start.html) |

| [gitleaks](https://github.com/gitleaks/gitleaks) | `gitleaks` | Secret scanning (also the global commit hook) | `.gitleaks.toml` / `.gitleaksignore` per repo | [README](https://github.com/gitleaks/gitleaks#usage) |
| [trufflehog](https://github.com/trufflesecurity/trufflehog) | `trufflehog` | Secret scanning with live verification | none | [docs](https://docs.trufflesecurity.com) |
| [osv-scanner](https://github.com/google/osv-scanner) | `osv-scanner` | Known vulnerabilities in dependencies | `osv-scanner.toml` per repo | [docs](https://google.github.io/osv-scanner/) |
| [trivy](https://github.com/aquasecurity/trivy) | `trivy` | Image, filesystem and IaC scanning | `trivy.yaml`, `.trivyignore` per repo | [docs](https://trivy.dev/latest/docs/) |
| [shellcheck](https://github.com/koalaman/shellcheck) | `shellcheck` | Shell script linting | `.shellcheckrc` per repo | [wiki](https://www.shellcheck.net/wiki/) |
| [actionlint](https://github.com/rhysd/actionlint) | `actionlint` | GitHub Actions workflow linting | none | [docs](https://github.com/rhysd/actionlint/blob/main/docs/usage.md) |
| [zizmor](https://github.com/zizmorcore/zizmor) | `zizmor` | GitHub Actions security audit | `zizmor.yml` per repo | [docs](https://docs.zizmor.sh) |

> mise warns that `actionlint` is deprecated in favour of its fork `jactionlint`. The upstream project is kept here on purpose.

> Use `ast-grep`, not `sg`: `/usr/bin/sg` is shadow-utils' "switch group" command.

## Installed by their own scripts

| Tool | Command | Installed by | Location | Upgrade |
| --- | --- | --- | --- | --- |
| [zsh](https://www.zsh.org) | `zsh` | `run_once_before_10-install-zsh.sh` | system package | package manager |
| [Oh My Zsh](https://ohmyz.sh) + plugins | — | `run_once_after_29-install-ohmyzsh.sh` | `~/.oh-my-zsh` | `omz update` |
| [fzf](https://github.com/junegunn/fzf) | `fzf`, Ctrl-T, Alt-C | `run_once_after_24-install-fzf.sh` | `~/.fzf` | `cd ~/.fzf && git pull && ./install --bin` |
| [Neovim](https://neovim.io) + [NvChad](https://nvchad.com) | `nvim`, `vim`, `vi` | `run_once_after_25-install-nvim.sh.tmpl` and `.chezmoiexternal.toml.tmpl` | binary in `/opt/nvim-linux-*`; config in `~/.config/nvim` | re-run the script for Neovim; `chezmoi apply -R always` for NvChad |
| [uv](https://docs.astral.sh/uv/) | `uv`, `uvx` | `run_once_after_21-install-uv.sh` | `~/.local/bin` | `uv self update` |
| [Pixi](https://pixi.prefix.dev/) | `pixi` | `run_once_after_23-install-pixi.sh` | `~/.pixi/bin` | `pixi self-update` |
| uv tools: skillevaluator, prek, graphify | — | `run_onchange_after_30-install-uv-tools.sh.tmpl` | `~/.local/bin` | `uv tool upgrade --all` |
| [bun](https://bun.sh) | `bun` | `run_once_after_22-install-bun.sh` | `~/.bun` | `bun upgrade` |
| [gh](https://cli.github.com) + gh-stack | `gh` | `run_onchange_after_11-install-gh.sh.tmpl` | apt repo, or `~/.local/bin` | package manager, or bump `gh.minVersion` |
| [Copilot CLI](https://github.com/github/copilot-cli) | `copilot` | `run_onchange_after_28-install-copilot-cli.sh.tmpl` | `~/.local/bin` | re-run the script |
| rm guard | `rm` | `dot_local/bin/executable_rm` (`rmGuard`) | `~/.local/bin` | chezmoi |
| git-secret-scan, sec-scan | `sec-scan` | `dot_local/bin/` (`securityTools`) | `~/.local/bin` | chezmoi |
| [cim](https://github.com/analogdevicesinc/cim) | `cim` | `run_once_after_27-install-cim.sh` | `~/.local/bin` | `cim utils update` |
| [fastfetch](https://github.com/fastfetch-cli/fastfetch) | `fastfetch` | `run_onchange_after_26-install-fastfetch.sh.tmpl` | `~/.local/bin` | `chezmoi execute-template < home/.chezmoiscripts/run_onchange_after_26-install-fastfetch.sh.tmpl \| bash` |
| [Git](https://git-scm.com) (from source) | `git` | `run_after_12-install-git-source.sh.tmpl` | `/usr/local` | automatic on `chezmoi apply` |
| [ripgrep](https://github.com/BurntSushi/ripgrep), [tmux](https://github.com/tmux/tmux), [docker](https://docs.docker.com) | `rg`, `tmux`, `docker` | not managed: distro packages / Docker Desktop | system | package manager |

## Zsh plugins

| Plugin | What it does |
| --- | --- |
| [git](https://github.com/ohmyzsh/ohmyzsh/tree/master/plugins/git) | Git aliases (`gst`, `gco`, …) |
| [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting) | Colours commands as you type (red means not found) |
| [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions) | Grey suggestions from history |
| [fzf](https://github.com/ohmyzsh/ohmyzsh/tree/master/plugins/fzf) | fzf key bindings and completion |
| [fzf-tab](https://github.com/Aloxaf/fzf-tab) | Tab completion through fzf |
| [fzf-zsh-plugin](https://github.com/unixorn/fzf-zsh-plugin) | Extra fzf helper scripts on `PATH` |
