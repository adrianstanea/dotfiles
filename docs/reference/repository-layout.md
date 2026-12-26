# Repository layout

`.chezmoiroot` contains `home`, so chezmoi's **source directory** is `home/`. Everything outside it is repository tooling and never lands in `~`.

## Top level

| Path | Purpose |
| --- | --- |
| `install` | Bootstrap: installs the pinned chezmoi release (sha256 checked) if needed, then `chezmoi init --apply --promptDefaults` on this checkout |
| `scripts/provision` | Runs the Ansible playbook; used by chezmoi and `mise run provision` ([chezmoi scripts](chezmoi-scripts.md#system-provisioning-ansible)) |
| `scripts/python/` | Testable settings merge helpers embedded or called by chezmoi scripts |
| `ansible/` | `site.yml`, `ansible.cfg`, `requirements.yml` (pinned collections) and `roles/`: everything that needs root. Never deployed to `$HOME` |
| `docs/` | This documentation |
| `zensical.toml` | Docs site config: navigation, theme, Markdown extensions ([how-to](../how-to/build-the-docs.md)) |
| `mise.toml` | Pinned repository dev tools and tasks: `mise run test`, `test:python`, `test:container`, `lint`, `fmt`, `render`, `docs`, `docs:build`, `scan` ([how-to](../how-to/test-the-dotfiles.md)) |
| `tests/` | `render.py`, Python tests, bats suites, lint runner, and Docker-based integration harness in `tests/container/` |
| `.github/workflows/ci.yml` | CI: `mise run test` plus a four-image install/apply matrix on every push and PR |
| `.github/workflows/docs.yml` | CI: builds the docs on PRs and deploys them to GitHub Pages from `main` |
| `.pre-commit-config.yaml` | prek hooks: gitleaks, `mise run lint`, bats |
| `.gitleaks.toml` | gitleaks rules: the defaults plus credentials in URLs |
| `.github/workflows/secret-scan.yml` | CI: gitleaks + TruffleHog on push and PR, plus a weekly full rescan |
| `.gitattributes` | Stores images, fonts, archives and packages with Git LFS (needs `git lfs install`) |
| `.gitignore` | Keeps `*.secrets`, `local.zsh`, `90-local.zsh` and `.gitconfig.local` out of Git |

## Source → target (`home/`)

| Source | Target | Notes |
| --- | --- | --- |
| `dot_zshrc` | `~/.zshrc` | Entry point: sources `~/.config/zsh/*.zsh` in order |
| `dot_config/zsh/NN-*.zsh` | `~/.config/zsh/` | [Zsh modules](zsh-modules.md) |
| `dot_gitconfig.tmpl` | `~/.gitconfig` | [Git configuration](git.md) |
| `dot_config/git/accounts/*.gitconfig.tmpl` | `~/.config/git/accounts/` | One identity per GitHub account |
| `dot_config/git/gh-accounts.tsv.tmpl` | `~/.config/git/gh-accounts.tsv` | Rules for the credential helper |
| `dot_local/bin/executable_git-credential-gh-account` | `~/.local/bin/git-credential-gh-account` | Per-directory GitHub credentials |
| `dot_local/bin/executable_rm` | `~/.local/bin/rm` | [rm guard](../how-to/guard-against-accidental-deletion.md) (`rmGuard`) |
| `dot_local/bin/executable_git-commit-policy` | `~/.local/bin/git-commit-policy` | [Commit policy](../how-to/write-commit-messages.md) (`commitPolicy`) |
| `dot_local/bin/executable_git-secret-scan` | `~/.local/bin/git-secret-scan` | Global commit hook (`securityTools`) |
| `dot_local/bin/executable_git-file-guard` | `~/.local/bin/git-file-guard` | Global [file checks](../how-to/scan-for-security-issues.md#every-commit-gets-basic-file-checks) (`fileGuard`) |
| `dot_local/bin/executable_sec-scan` | `~/.local/bin/sec-scan` | [Project security scan](../how-to/scan-for-security-issues.md) (`securityTools`) |
| `modify_dot_bashrc` | `~/.bashrc` | Keeps marked blocks (mise shims and `~/.local/bin` on `PATH`; `exec zsh` in containers) and leaves the rest of the file alone |
| `dot_claude/modify_settings.json.tmpl` | `~/.claude/settings.json` | Merges the ai-bootstrap marketplace, plugins and ask rules into Claude's own settings (`aiTooling`) |
| `dot_claude/rules/github-publication-safety.md` | `~/.claude/rules/github-publication-safety.md` | [Pull requests need approval](../explanation/security-model.md#github-publication-requires-approval) (Claude Code) |
| `dot_codex/AGENTS.md` | `~/.codex/AGENTS.md` | The same rule for Codex |
| `dot_copilot/copilot-instructions.md` | `~/.copilot/copilot-instructions.md` | The same rule for the Copilot CLI |
| `.chezmoiexternal.toml.tmpl` | `~/.oh-my-zsh` and its custom plugins, plus `~/.claude/CLAUDE.md`, `~/.copilot/instructions/ai-bootstrap.instructions.md`, `~/.local/bin/agent-check`, `~/.config/zellij/plugins/` | Oh My Zsh at the commits pinned in `ohMyZsh`, and personal agent tooling fetched at `aiBootstrap.ref` (`aiTooling`), and the zellij navigation plugin at the version and checksum in `zellijNavigator` (`cliTools`) |
| `dot_local/bin/executable_wsl-cleanup` | `~/.local/bin/wsl-cleanup` | [Disk cleanup](wsl-cleanup.md) |
| `dot_config/mise/config.toml` | `~/.config/mise/config.toml` | Core tools from mise (uv, bun, Pixi, fzf, Neovim, tree-sitter, cim) |
| `dot_config/mise/conf.d/*.toml` | `~/.config/mise/conf.d/` | Optional tool sets: `cli-tools` (`cliTools`), `copilot` (`copilotCli`), `fastfetch` (`fastfetch`), `dev-tools` (`devTools`), `rust` (`rustTools`), `cmake` (`cmakeTools`) |
| `dot_config/nvim/` | `~/.config/nvim/` | [Neovim](neovim.md) |
| `dot_config/starship.toml` | `~/.config/starship.toml` | Prompt |
| `dot_config/atuin/config.toml` | `~/.config/atuin/config.toml` | History search |
| `dot_config/jj/config.toml.tmpl` | `~/.config/jj/config.toml` | jj identity per directory |
| `dot_config/lazygit/config.yml` | `~/.config/lazygit/config.yml` | Uses delta |
| `dot_config/fastfetch/config.jsonc` | `~/.config/fastfetch/config.jsonc` | Greeting |
| `dot_config/ghostty/config.ghostty` | `~/.config/ghostty/config.ghostty` | Ghostty theme |
| `dot_config/zellij/` | `~/.config/zellij/` | Keybindings and the `dev` layout (`cliTools`) |
| `run_*` | (not files) | Installers; see [chezmoi scripts](chezmoi-scripts.md) |
| `.chezmoi.toml.tmpl` | `~/.config/chezmoi/chezmoi.toml` (on `init`) | Feature questions |
| `.chezmoidata/*.yaml` | (template data) | [Data files](configuration.md#data-files) |
| `.chezmoitemplates/git-account.tmpl` | (shared template) | Renders one `[user]` block |
| `.chezmoiignore` | (rules, a template) | Machine-local files chezmoi must never touch, plus files of disabled features |

## chezmoi name prefixes and suffixes

| In the source name | Means |
| --- | --- |
| `dot_` | Target starts with `.` |
| `executable_` | Target is mode 755 |
| `private_` | Target is mode 600/700 (not used yet) |
| `.tmpl` suffix | Rendered as a Go template with chezmoi data |
| `run_` | A script, not a file |
| `run_once_` | Runs once per machine (until its content changes) |
| `run_onchange_` | Runs again whenever its rendered content changes |
| `before_` / `after_` | Runs before / after files are written |

Full list: [chezmoi source state attributes](https://www.chezmoi.io/reference/source-state-attributes/).
