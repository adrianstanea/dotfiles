# chezmoi scripts

Every installer in `home/.chezmoiscripts/`, in the order chezmoi runs them: `before_` scripts, then files, then `after_` scripts; the two-digit number fixes the order within each group. Gates read the merged flags from the `features` template and the detected machine `facts`; a disabled script renders empty and chezmoi skips it. Each script is idempotent and reports "already installed" or "up to date" when there is nothing to do.

**When it runs again:** *once* = only the first time on a machine (or after its content changes); *on change* = whenever its rendered content changes (the content includes the data it uses); *always* = on every `chezmoi apply`.

| Script | Runs | Gate | Does | Needs sudo |
| --- | --- | --- | --- | --- |
| `run_once_before_10-install-zsh.sh` | once, first | none | Installs zsh (apt, dnf, pacman, zypper, apk) | yes |
| `run_once_after_90-create-local-settings.sh` | once | none | Creates the untracked `~/.zshrc.secrets`, `local.zsh` and `~/.gitconfig.local` templates if missing | no |
| `run_once_after_22-install-bun.sh` | once | none | Installs the required `unzip` package, then bun into `~/.bun` | only if `unzip` is missing |
| `run_onchange_after_13-install-cfs.sh.tmpl` | on change of `cfs` | `cfs` | Downloads CodeFusion Studio, checks `cfs.sha256`, installs it silently | for apt prerequisites |
| `run_once_after_27-install-cim.sh` | once | none | cim into `~/.local/bin`; lists missing prerequisites | no |
| `run_onchange_after_28-install-copilot-cli.sh.tmpl` | on change | `copilotCli` | Latest Copilot CLI, checksum verified | no |
| `run_onchange_after_26-install-fastfetch.sh.tmpl` | on change | `fastfetch` | Latest fastfetch, sha256 from the GitHub release digest | no |
| `run_once_after_24-install-fzf.sh` | once | none | Clones fzf into `~/.fzf` and runs its installer | no |
| `run_onchange_after_11-install-gh.sh.tmpl` | on change | none | gh ≥ `gh.minVersion` (apt repo, distro package or tarball), then `gh.extensions` | if available |
| `run_onchange_before_20-install-mise.sh.tmpl` | on change | `cliTools` | Latest mise into `~/.local/bin`, checked against `SHASUMS256.txt` | no |
| `run_once_after_25-install-nvim.sh.tmpl` | once | Linux | Neovim release into `/opt`, linked from `/usr/local/bin/nvim` | yes |
| `run_once_after_29-install-ohmyzsh.sh` | once | none | Oh My Zsh plus 4 custom plugins | no |
| `run_once_after_23-install-pixi.sh` | once | none | Pixi into `~/.pixi` without modifying shell files | no |
| `run_once_after_14-install-texlive.sh.tmpl` | once | `texlive` | TeX Live `texlive.year` / `texlive.scheme` | yes |
| `run_once_before_00-fix-home-ownership.sh` | once, first | none | `sudo chown -R` on `~/.local` and `~/.config` only if another user owns files there (some container images) | only then |
| `run_once_after_21-install-uv.sh` | once | none | uv into `~/.local/bin` | no |
| `run_after_12-install-git-source.sh.tmpl` | **always** | `gitSource` | `scripts/install-git-from-source`; rebuilds only when the version differs | yes |
| `run_onchange_after_41-configure-cfs.sh.tmpl` | on change of `cfs` | `cfs`, Linux | CFS VS Code extension in the VS Code server, MCP port settings, `cfs-debug` in Claude Code, debug-probe udev rule | for the udev rule |
| `run_onchange_after_40-configure-ai-approval-policy.sh` | on change | none | Merges the [pull request approval policy](../explanation/security-model.md#github-publication-requires-approval) into each VS Code settings file it finds (Machine and User) | no |
| `run_onchange_after_32-install-claude-research.sh.tmpl` | on change of `claudeResearch` | `claudeResearch` | `arxiv` MCP server, ADI CodeFusion Studio marketplace and the `cfs-skills` and `huggingface-skills` plugins in Claude Code (user scope) | no |
| `run_onchange_after_42-enable-ghostty-service.sh.tmpl` | on change | `ghostty`, not in a container | `systemctl --user enable` Ghostty's unit | no |
| `run_onchange_after_10-install-packages.sh.tmpl` | on change | `ghostty`, `aiTooling` | `pacman -S --needed` unzip (and ghostty, stow) on Arch; on apt systems only `stow` (`aiTooling`) | yes |
| `run_onchange_after_31-install-external-skills.sh.tmpl` | on change of `externalSkills` | `aiTooling` | `gh skill install … --scope user` for each entry (gh 2.90+) | no |
| `run_onchange_after_20-install-mise-tools.sh.tmpl` | on change of `mise/config.toml` | `cliTools` | `mise install --yes` with your gh token, then `tldr --update` | no |
| `run_onchange_after_30-install-uv-tools.sh.tmpl` | on change of `uvTools` | none | `uv tool install` / `upgrade` for each entry | no |
| `run_once_after_91-install-repo-hooks.sh.tmpl` | once | none | `prek install --prepare-hooks` in this checkout | no |
| `run_once_after_92-set-devcontainer-shell.sh.tmpl` | once | `facts.isContainer` | `exec zsh` hook in `~/.bashrc` and VS Code terminal profile | no |
| `run_once_after_50-set-login-shell.sh` | once | Linux | `chsh` to zsh (adds it to `/etc/shells`) | yes |

## Useful commands

```bash
chezmoi apply --dry-run --verbose     # show what would run, without running it
chezmoi state dump --format=yaml      # see which run_once/onchange scripts chezmoi remembers
chezmoi execute-template < home/.chezmoiscripts/run_onchange_after_26-install-fastfetch.sh.tmpl | bash   # run one script by hand
```

To make **one** `run_once_` script run again, change its content (even a comment), or run it by hand as shown above. `chezmoi state delete-bucket --bucket=scriptState` makes **every** script run again on the next apply.
