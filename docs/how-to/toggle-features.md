# Choose a profile and compose features

A machine's setup is **one profile plus any number of feature overrides**:

```
profile (a set of defaults)  +  [data.features] (your overrides)  =  what gets installed
```

Both live in `~/.config/chezmoi/chezmoi.toml`, which is local to the machine and never committed.

```toml
[data]
profile = "workstation"     # pick exactly one

[data.features]             # optional; each line overrides the profile
rustTools = true            # add something the profile leaves off
fastfetch = false           # drop something the profile turns on
```

An entry under `[data.features]` always wins over the profile. A flag that is not listed there follows the profile.

## Pick a profile

| Profile | Use it for | On by default |
| --- | --- | --- |
| `workstation` | Personal machine or WSL distribution | `gitSource`, `cliTools`, `devTools`, `fastfetch`, `copilotCli`, `aiTooling`, `securityTools`, `rmGuard`, `commitPolicy`, `fileGuard` |
| `container` | Dev container or Codespace | `cliTools`, `copilotCli`, `aiTooling`, `securityTools`, `rmGuard`, `commitPolicy`, `fileGuard` |
| `minimal` | Servers and throwaway machines | `rmGuard`, `commitPolicy` |

`rustTools`, `cmakeTools`, `cfs`, `claudeResearch`, `texlive`, `ghostty`, `dnsTools` and `desktopApps` are off in every profile: you opt in. What each flag installs is listed in [Feature flags](../reference/configuration.md#feature-flags).

`chezmoi init` asks for the profile once, suggesting `container` inside a container and `workstation` elsewhere.

## Compose features

Each recipe is a complete `[data]` section.

**Workstation for C++ and Rust**

```toml
[data]
profile = "workstation"

[data.features]
rustTools = true
cmakeTools = true
```

**Embedded workstation with LaTeX**

```toml
[data]
profile = "workstation"

[data.features]
cfs = true
cmakeTools = true
texlive = true
```

**Dev container for a Rust project**

```toml
[data]
profile = "container"

[data.features]
rustTools = true
```

**Minimal server that still has the CLI tools**

```toml
[data]
profile = "minimal"

[data.features]
cliTools = true
securityTools = true
```

### Features that build on each other

| Feature | Also needs | Why |
| --- | --- | --- |
| `devTools` | `cliTools` | Several language servers run on Node |
| `securityTools` | `cliTools` | The scanners are part of the CLI toolset |
| `rustTools` | `devTools`, only to debug | `lldb-dap` comes with `devTools` |

`cmakeTools` works on its own. Nothing enables a dependency for you, so set both flags.

## Apply a change

```bash
chezmoi edit-config                                          # edit chezmoi.toml
chezmoi execute-template '{{ includeTemplate "features" . }}'  # the resulting flags
chezmoi diff                                                 # what would change
chezmoi apply
```

Features that install system packages ask for your sudo password during `apply`.

## Change the profile

Edit `profile` under `[data]`, then apply. Lines under `[data.features]` keep overriding the new profile, so delete any you no longer want. `chezmoi init` writes `cfs`, `claudeResearch`, `texlive` and `ghostty` there with your answers.

## Answer the questions again

```bash
chezmoi init
```

Questions are asked only for values missing from your config. To be asked about one again, delete its line from `chezmoi.toml` first. Your other overrides are kept.

## Try a combination without saving it

```bash
chezmoi diff --override-data '{"profile":"minimal"}'
chezmoi execute-template --override-data '{"features":{"rustTools":true}}' '{{ includeTemplate "features" . }}'
```

## What turning a feature off does

Turning a flag off **stops future installs**. It never uninstalls anything:

| Feature | To remove it by hand |
| --- | --- |
| `devTools` | `rm ~/.config/mise/conf.d/dev-tools.toml`, then `mise prune`; remove the C/C++ packages with your package manager |
| `rustTools`, `cmakeTools` | `rm ~/.config/mise/conf.d/rust.toml` or `cmake.toml`, then `mise prune` |
| `cliTools`, `fastfetch`, `copilotCli` | `rm ~/.config/mise/conf.d/<set>.toml` (chezmoi leaves an ignored file in place), then `mise prune`. Without fastfetch the greeting disappears by itself |
| `desktopApps` | `sudo pacman -R okular mpv gwenview obsidian cmus` |
| `gitSource` | `sudo rm /usr/local/bin/git` and the rest of the `/usr/local` install |
| `ghostty` | `systemctl --user disable app-com.mitchellh.ghostty.service`, then `sudo pacman -R ghostty` |
| `cfs` | Run the uninstaller in `~/analog/cfs/<version>`, or delete that directory |
| `texlive` | `rm -rf ~/.local/texlive/<year>` |
