# Feature flags and data files

## Feature flags

Asked once by `chezmoi init` (from `home/.chezmoi.toml.tmpl`) and stored under `[data.features]` in `~/.config/chezmoi/chezmoi.toml`. `install` answers every question with its default. See [Turn features on or off](../how-to/toggle-features.md).

| Flag | Default | Effect | Platforms |
| --- | --- | --- | --- |
| `gitSource` | `true` | Build the latest stable Git into `/usr/local` on every apply | Linux (apt, dnf, pacman, zypper) |
| `cliTools` | `true` | Install mise and the CLI toolset (replaces nvm) | Linux x86_64 / arm64 |
| `fastfetch` | `true` | Install fastfetch; the greeting shows when it's installed | Linux x86_64 / arm64 |
| `rmGuard` | `true` | Install the `rm` wrapper that refuses to delete protected paths and unsaved Git work | any |
| `commitPolicy` | `true` | Global commit-msg policy: no `Co-authored-by` or AI attribution; `type(scope): Summary`, 72 columns and an automatic `Signed-off-by` | Git 2.54+ |
| `securityTools` | `true` | Global gitleaks commit hook and `sec-scan` (the scanners themselves are in the mise toolset) | Git 2.54+ for the hook |
| `aiTooling` | `true` | AI-agent layer: `~/.claude/CLAUDE.md` and plugin marketplace from ai-bootstrap (`aiBootstrap` in `tools.yaml`), merged into `~/.claude/settings.json` with ask rules for pushes and PR actions; `externalSkills`; GNU Stow | gh 2.90+ for skills |
| `copilotCli` | `true` | Install the standalone GitHub Copilot CLI | Linux x86_64 / arm64 |
| `cfs` | `false` | Download (checksum verified) and silent install of CodeFusion Studio, its VS Code extension, the `cfs-debug` MCP server for Claude Code, a udev rule for the debug probes and `adi-usb-attach` ([how-to](../how-to/debug-adi-boards-from-wsl.md)) | Linux, WSL2 |
| `claudeResearch` | `false` | At user scope in Claude Code: the pinned `arxiv` MCP server, the `adi-codefusion-studio` marketplace with `cfs-skills`, and `huggingface-skills` ([how-to](../how-to/set-up-claude-research-tools.md)) | Claude Code and uv installed |
| `texlive` | `false` | TeX Live via the network installer (several GB) | Linux |
| `ghostty` | `false` | `pacman -S ghostty` | Arch Linux |
| `zsh` | `false` | `pacman -S zsh` (zsh is installed anyway by `run_once_before_install-zsh.sh`) | Arch Linux |
| `unzip` | `false` | `pacman -S unzip` as an optional package; the Bun installer also installs it automatically when needed on supported Linux distributions | Linux |
| `ghosttyService` | `false` | Enable Ghostty's user unit for `graphical-session.target` | Linux with systemd |

Per-repository Git setting (not chezmoi data):

| Setting | Effect |
| --- | --- |
| `git config commitPolicy.format false` | This repository keeps its own message convention: no format checks and no automatic sign-off. The co-author ban stays |

Other values at the top level of `[data]`:

| Key | Default | Effect |
| --- | --- | --- |
| `githubDefault` | `""` | Overrides `github.default` on this machine only |

## Data files

`home/.chezmoidata/*.yaml` are merged into the template data on every run. Editing them changes the rendered `run_onchange_` scripts, so the matching installers run again.

### `github.yaml`

GitHub accounts and the rules that pick them ([explanation](../explanation/github-accounts.md)).

| Key | Meaning |
| --- | --- |
| `github.default` | Account used when no rule matches |
| `github.accounts[].user` | GitHub login |
| `github.accounts[].name` / `.email` | Commit identity (git and jj) |
| `github.accounts[].dirs` | Directory trees owned by the account; longest match wins |
| `github.accounts[].owners` | Repository owners (users/orgs) owned by the account; used outside the trees |

### `tools.yaml`

| Key | Meaning |
| --- | --- |
| `gh.minVersion` | Minimum gh version; older gh is upgraded (currently 2.90.0) |
| `gh.extensions` | gh extensions to install (currently `github/gh-stack`) |
| `uvTools[]` | `name` (PyPI), optional `python`, optional `spec` (for example `==1.2.3`) |

### `packages.yaml`

| Key | Meaning |
| --- | --- |
| `cfs.version` / `cfs.downloadPage` | CodeFusion Studio version and its install guide |
| `cfs.installerUrl` / `cfs.sha256` | Installer URL (`{version}` is replaced) and its pinned checksum; `"PENDING"` prints the value to pin |
| `cfs.licenseUrl` | License terms the silent install accepts |
| `cfs.mcpPort` | Fixed port of the CFS AI Debug Assistant (MCP) server, registered with Claude Code as `cfs-debug` |
| `cfs.debugProbes[]` | `name`, `vid`, `pid` of each USB debug probe or serial bridge (MAX32625PICO, Olimex ARM-USB-OCD-H, FT231X), used by the udev rule and `adi-usb-attach` |
| `claudeResearch.arxivMcpVersion` | Pinned version of `arxiv-mcp-server` run by `uvx` |
| `claudeResearch.marketplaces[]` / `plugins[]` | Marketplaces (`name`, `source`) and plugin ids (`plugin@marketplace`) installed at user scope |
| `texlive.year` / `texlive.scheme` | TeX Live release and scheme |

### Not in `.chezmoidata`

The CLI toolset list is `home/dot_config/mise/config.toml`, a real mise config, so `mise` commands read it directly.
