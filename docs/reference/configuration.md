# Feature flags and data files

## Profiles

`chezmoi init` asks for a **profile** once and stores it as `profile` under `[data]` in `~/.config/chezmoi/chezmoi.toml`. The profile picks the default of every feature flag (see [Choose a profile and compose features](../how-to/toggle-features.md) for recipes); `install` uses `container` inside a container and `workstation` elsewhere.

| Profile | For |
| --- | --- |
| `workstation` | Personal machine or WSL distribution with the full toolset |
| `container` | Dev container or Codespace; no slow builds or GUI pieces |
| `minimal` | Shell and Git configuration only, for servers and throwaway machines |

## Feature flags

The defaults per profile live in `home/.chezmoidata/profiles.yaml` (`featureDefaults`). An entry under `[data.features]` in `chezmoi.toml` overrides the profile; delete it to go back to the default. `chezmoi init` asks only about the heavy opt-in flags (`cfs`, `claudeResearch`, `texlive`, `ghostty`) and keeps every override already in the config. Templates read the merged flags through the `features` template (`home/.chezmoitemplates/features`), so a misspelled flag fails the render instead of silently reading as false. See [Choose a profile and compose features](../how-to/toggle-features.md).

| Flag | workstation | container | minimal | Effect | Platforms |
| --- | --- | --- | --- | --- | --- |
| `gitSource` | on | off | off | Build the Git release pinned in `gitSource` into `/usr/local` (Ansible `git_source` role) | Linux (apt, dnf, pacman, zypper) |
| `cliTools` | on | on | off | The CLI toolset in `~/.config/mise/conf.d/cli-tools.toml`, from Node (replaces nvm) to the security scanners. mise and the core tools are always installed | Linux x86_64 / arm64 |
| `devTools` | on | off | off | [Neovim language tools](neovim.md#language-support) with mise (`conf.d/dev-tools.toml`), C/C++ packages with Ansible. Needs `cliTools` for Node | Linux x86_64 / arm64 |
| `rustTools` | off | off | off | Rust with rust-analyzer, clippy and rustfmt via mise (`conf.d/rust.toml`); gcc with Ansible | Linux x86_64 / arm64 |
| `cmakeTools` | off | off | off | Latest CMake, Ninja, neocmakelsp and gersemi with mise (`conf.d/cmake.toml`) | Linux x86_64 / arm64 |
| `fastfetch` | on | off | off | Install fastfetch with mise; the greeting shows when it's installed | Linux x86_64 / arm64 |
| `rmGuard` | on | on | on | Install the `rm` wrapper that refuses to delete protected paths and unsaved Git work | any |
| `commitPolicy` | on | on | on | Global commit-msg policy: no `Co-authored-by` or AI attribution; `type(scope): Summary`, 72 columns and an automatic `Signed-off-by` | Git 2.54+ |
| `fileGuard` | on | on | off | Global pre-commit [file checks](../how-to/scan-for-security-issues.md#every-commit-gets-basic-file-checks) with prek builtins | Git 2.54+, prek |
| `securityTools` | on | on | off | Global gitleaks commit hook and `sec-scan` (the scanners themselves are in the mise toolset) | Git 2.54+ for the hook |
| `aiTooling` | on | on | off | AI-agent layer: `~/.claude/CLAUDE.md` and plugin marketplace from ai-bootstrap (`aiBootstrap` in `tools.yaml`), merged into `~/.claude/settings.json` with ask rules for pushes and PR actions; `externalSkills` | gh 2.90+ for skills |
| `copilotCli` | on | on | off | Install the standalone GitHub Copilot CLI with mise | Linux x86_64 / arm64 |
| `cfs` | asked | asked | asked | Download (checksum verified) and silent install of CodeFusion Studio, its VS Code extension, the `cfs-debug` MCP server for Claude Code, a udev rule for the debug probes and `adi-usb-attach` ([how-to](../how-to/debug-adi-boards-from-wsl.md)) | Linux, WSL2 |
| `claudeResearch` | asked | asked | asked | At user scope in Claude Code: the pinned `arxiv` MCP server, the `adi-codefusion-studio` marketplace with `cfs-skills`, and `huggingface-skills` ([how-to](../how-to/set-up-claude-research-tools.md)) | Claude Code and uv installed |
| `texlive` | asked | asked | asked | TeX Live in `~/.local/texlive/<year>` via the network installer (several GB, no sudo) | Linux x86_64 |
| `desktopApps` | off | off | off | `pacman -S okular mpv gwenview obsidian cmus`; Okular, Gwenview and mpv become the default PDF, image and video apps | Arch Linux |
| `dnsTools` | off | off | off | `pacman -S bind` for `dig`, `host` and `nslookup` | Arch Linux |
| `ghostty` | asked | asked | asked | `pacman -S ghostty`, and enable Ghostty's user unit for `graphical-session.target` (not in containers) | Arch Linux with systemd |

Asked flags default to off. The old `zsh`, `unzip` and `ghosttyService` flags are gone: zsh is always installed, unzip is a base package on Arch, and `ghostty` covers the service. A re-run of `chezmoi init` turns an old `ghosttyService = true` into `ghostty = true`.

## Machine facts

The `facts` template (`home/.chezmoitemplates/facts`) detects these on every apply. Set a value under `[data.facts]` in `chezmoi.toml` to override a wrong detection; the test fixtures in `tests/fixtures/` use this to render other machines.

| Fact | Meaning |
| --- | --- |
| `osId` | `ID` from `/etc/os-release` (`ubuntu`, `debian`, `arch`, ...), else the Go OS name |
| `pkgManager` | First of `pacman`, `apt-get`, `dnf`, `zypper`, `apk`, `brew` found on `PATH` |
| `isArch` | Arch Linux or a derivative (`ID_LIKE` contains `arch`) |
| `isWsl` | Linux kernel built by Microsoft (WSL2) |
| `isContainer` | `/.dockerenv` or `/run/.containerenv` exists, or `REMOTE_CONTAINERS`, `CODESPACES` or `DEVCONTAINER` is set |

Per-repository Git setting (not chezmoi data):

| Setting | Effect |
| --- | --- |
| `git config commitPolicy.format false` | This repository keeps its own message convention: no format checks and no automatic sign-off. The co-author ban stays |

Other values at the top level of `[data]`:

| Key | Default | Effect |
| --- | --- | --- |
| `profile` | asked | `workstation`, `container` or `minimal`; see [Profiles](#profiles) |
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

### `profiles.yaml`

| Key | Meaning |
| --- | --- |
| `featureDefaults.<flag>.<profile>` | Default of each flag per profile; every flag must be listed |
| `profiles.<name>` | The profiles and what each is for |

### `packages.yaml`

| Key | Meaning |
| --- | --- |
| `cfs.version` / `cfs.downloadPage` | CodeFusion Studio version and its install guide |
| `cfs.installerUrl` / `cfs.sha256` | Installer URL (`{version}` is replaced) and its pinned checksum (required; ADI publishes none, so record it from a download) |
| `cfs.licenseUrl` | License terms the silent install accepts |
| `cfs.mcpPort` | Fixed port of the CFS AI Debug Assistant (MCP) server, registered with Claude Code as `cfs-debug` |
| `cfs.debugProbes[]` | `name`, `vid`, `pid` of each USB debug probe or serial bridge (MAX32625PICO, Olimex ARM-USB-OCD-H, FT231X), used by the udev rule and `adi-usb-attach` |
| `claudeResearch.arxivMcpVersion` | Pinned version of `arxiv-mcp-server` run by `uvx` |
| `claudeResearch.marketplaces[]` / `plugins[]` | Marketplaces (`name`, `source`) and plugin ids (`plugin@marketplace`) installed at user scope |
| `texlive.year` / `texlive.scheme` | TeX Live release and scheme |

### Not in `.chezmoidata`

The mise tool lists are `home/dot_config/mise/config.toml` (core) and `home/dot_config/mise/conf.d/*.toml` (optional sets), real mise configs, so `mise` commands read them directly.
