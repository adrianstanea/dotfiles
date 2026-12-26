# CLI tools

Every tool in the environment: where it comes from, where it is configured, and where to learn it properly.

## Managed by mise

Declared in `home/dot_config/mise/conf.d/cli-tools.toml` (`cliTools`) and installed into `~/.local/share/mise` ([how to add one](../how-to/manage-cli-tools.md)). Versions are `latest` at install time; `mise upgrade` moves them forward.

| Tool | Command | What for | Config (source → target) | Learn |
| --- | --- | --- | --- | --- |
| [node](https://nodejs.org) | `node`, `npm`, `npx` | JavaScript runtime, LTS (replaces nvm) | `.nvmrc` / `mise.toml` per project | [mise Node docs](https://mise.jdx.dev/lang/node.html) |
| [Dev Container CLI](https://github.com/devcontainers/cli) | `devcontainer` | Build, run and inspect Dev Containers outside VS Code | `dot_config/mise/conf.d/cli-tools.toml` → `~/.config/mise/conf.d/cli-tools.toml` | [CLI reference](https://github.com/devcontainers/cli/blob/main/docs/specs/devcontainer-reference.md) |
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
| [btop](https://github.com/aristocratos/btop) | `btop` | Resource monitor | `dot_config/btop/btop.conf` → `~/.config/btop/btop.conf` | [README](https://github.com/aristocratos/btop#usage) |
| [lazydocker](https://github.com/jesseduffield/lazydocker) | `lazydocker` | Docker/compose TUI | none | [README](https://github.com/jesseduffield/lazydocker#usage) |
| [yazi](https://github.com/sxyazi/yazi) | `y`, `yazi` | Terminal file manager | `~/.config/yazi` (optional) | [docs](https://yazi-rs.github.io/docs/quick-start) |
| [zellij](https://github.com/zellij-org/zellij) | `zellij` | Terminal multiplexer | `dot_config/zellij/` → `~/.config/zellij/` | [docs](https://zellij.dev/documentation/) |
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

### Configuring zoxide

`45-cli-tools.zsh` runs `eval "$(zoxide init zsh)"` after `compinit`, which completions require. No options are passed. `10-paths.zsh` sets `_ZO_EXCLUDE_DIRS` to `$HOME`, `/tmp/*` and `*/.worktrees/*`.

| `zoxide init` flag | Effect |
| --- | --- |
| `--cmd <name>` | Rename `z` and `zi`; `--cmd cd` replaces `cd` |
| `--hook <none\|prompt\|pwd>` | When a directory's score increases (default `pwd`: on every directory change) |
| `--no-cmd` | Define neither `z` nor `zi` |

Export variables before the `init` line, for example in `~/.config/zsh/10-paths.zsh`.

| Variable | Effect |
| --- | --- |
| `_ZO_EXCLUDE_DIRS` | Colon-separated globs never recorded. Defaults to `$HOME`; keep it in the list when overriding |
| `_ZO_ECHO=1` | Print the matched directory before jumping |
| `_ZO_FZF_OPTS` | fzf options for `zi` |
| `_ZO_MAXAGE` | Total score at which old entries are aged out (default `10000`) |
| `_ZO_RESOLVE_SYMLINKS=1` | Record the resolved path of a symlinked directory |
| `_ZO_DATA_DIR` | Database location (default `~/.local/share/zoxide`) |

## Core tools (mise)

Installed by mise on every machine from `~/.config/mise/config.toml`, or from a `conf.d` file when its flag is on. Upgrade with `mise upgrade`.

| Tool | Command | Config | Notes |
| --- | --- | --- | --- |
| [uv](https://docs.astral.sh/uv/) | `uv`, `uvx` | `config.toml` | Python packages and `uv tool` installs (`~/.local/bin`) |
| [bun](https://bun.sh) | `bun` | `config.toml` | `bun add -g` installs into `~/.bun/bin` |
| [Pixi](https://pixi.prefix.dev/) | `pixi` | `config.toml` | `pixi global` installs into `~/.pixi/bin` |
| [fzf](https://github.com/junegunn/fzf) | `fzf`, Ctrl-T, Alt-C | `config.toml` | Shell integration from the Oh My Zsh fzf plugin |
| [Neovim](https://neovim.io) + [NvChad](https://nvchad.com) | `nvim`, `vim`, `vi` | `config.toml` | Config in `~/.config/nvim` from `dot_config/nvim/`; [cheat sheet and language support](neovim.md) (C++, Python, Rust, web, Ansible, LaTeX, embedded) |
| [cim](https://github.com/analogdevicesinc/cim) | `cim` | `config.toml` | `github:analogdevicesinc/cim` backend |
| [Copilot CLI](https://github.com/github/copilot-cli) | `copilot` | `conf.d/copilot.toml` | `copilotCli` |
| [fastfetch](https://github.com/fastfetch-cli/fastfetch) | `fastfetch` | `conf.d/fastfetch.toml` | `fastfetch`; drives the greeting |

## Installed outside mise

| Tool | Command | Installed by | Location | Upgrade |
| --- | --- | --- | --- | --- |
| [zsh](https://www.zsh.org) | `zsh` | `packages` Ansible role | system package | package manager |
| [Oh My Zsh](https://ohmyz.sh) + plugins | — | `.chezmoiexternal.toml.tmpl`, commits pinned in `ohMyZsh` (`tools.yaml`) | `~/.oh-my-zsh` | bump a `ref`, then `chezmoi apply` (`omz update` is off) |
| uv tools: skillevaluator, prek, graphify | — | `run_onchange_after_30-install-uv-tools.sh.tmpl` | `~/.local/bin` | `uv tool upgrade --all` |
| [gh](https://cli.github.com) + gh-stack | `gh` | `gh` Ansible role | GitHub's apt repo or distro package | package manager, or bump `gh.minVersion` |
| rm guard | `rm` | `dot_local/bin/executable_rm` (`rmGuard`) | `~/.local/bin` | chezmoi |
| git-secret-scan, sec-scan | `sec-scan` | `dot_local/bin/` (`securityTools`) | `~/.local/bin` | chezmoi |
| [Git](https://git-scm.com) (from source) | `git` | `git_source` Ansible role (`gitSource`) | `/usr/local` | bump `gitSource.version` and `sha256` |
| [ripgrep](https://github.com/BurntSushi/ripgrep), [tmux](https://github.com/tmux/tmux), [docker](https://docs.docker.com) | `rg`, `tmux`, `docker` | not managed: distro packages / Docker Desktop | system | package manager |

## Desktop apps

Installed as system packages by the `packages` Ansible role on Arch Linux when `desktopApps` is on ([features](configuration.md)). Upgrade with the package manager. None of their settings are tracked.

| Tool | Command | What for | Config | Learn |
| --- | --- | --- | --- | --- |
| [Okular](https://okular.kde.org/) | `okular` | PDF and document viewer, default for PDFs; [VimTeX](neovim.md) uses it | in-app settings | [handbook](https://docs.kde.org/stable_kf6/en/okular/okular/) |
| [mpv](https://mpv.io) | `mpv` | Video and audio player, default for videos | `~/.config/mpv/` | [manual](https://mpv.io/manual/stable/) |
| [Gwenview](https://apps.kde.org/gwenview/) | `gwenview` | Image viewer, default for images | in-app settings | [handbook](https://docs.kde.org/stable_kf6/en/gwenview/gwenview/) |
| [Obsidian](https://obsidian.md) | `obsidian` | Markdown notes in local vaults | `.obsidian/` in each vault | [help](https://obsidian.md/help/) |
| [cmus](https://cmus.github.io/) | `cmus` | Terminal music player | `~/.config/cmus/` | [manual](https://github.com/cmus/cmus/blob/master/Doc/cmus.txt) |

## Zsh plugins

| Plugin | What it does |
| --- | --- |
| [git](https://github.com/ohmyzsh/ohmyzsh/tree/master/plugins/git) | Git aliases (`gst`, `gco`, …) |
| [sudo](https://github.com/ohmyzsh/ohmyzsh/tree/master/plugins/sudo) | Esc Esc prefixes `sudo` |
| [fancy-ctrl-z](https://github.com/ohmyzsh/ohmyzsh/tree/master/plugins/fancy-ctrl-z) | Ctrl-Z resumes the suspended job |
| [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting) | Colours commands as you type (red means not found) |
| [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions) | Grey suggestions from history |
| [fzf](https://github.com/ohmyzsh/ohmyzsh/tree/master/plugins/fzf) | fzf key bindings and completion |
| [fzf-tab](https://github.com/Aloxaf/fzf-tab) | Tab completion through fzf |
| [fzf-zsh-plugin](https://github.com/unixorn/fzf-zsh-plugin) | Extra fzf helper scripts on `PATH` |
| [forgit](https://github.com/wfxr/forgit) | `git forgit <command>`: fzf pickers for add, log, diff, checkout, stash |
| [zsh-you-should-use](https://github.com/MichaelAquilina/zsh-you-should-use) | Reminds you of an existing alias |
