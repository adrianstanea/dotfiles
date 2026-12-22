# chezmoi scripts

Every installer in `home/.chezmoiscripts/`, in the order chezmoi runs them: `before_` scripts, then files, then `after_` scripts; the two-digit number fixes the order within each group. Gates read the merged flags from the `features` template and the detected machine `facts`; a disabled script renders empty and chezmoi skips it. Each script is idempotent and reports "already installed" or "up to date" when there is nothing to do.

**When it runs again:** *once* = only the first time on a machine (or after its content changes); *on change* = whenever its rendered content changes (the content includes the data it uses); *always* = on every `chezmoi apply`.

| Script | Runs | Gate | Does | Needs sudo |
| --- | --- | --- | --- | --- |
| `run_once_before_10-install-zsh.sh` | once, first | none | Installs zsh (apt, dnf, pacman, zypper, apk) | yes |
| `run_once_after_90-create-local-settings.sh` | once | none | Creates the untracked `~/.zshrc.secrets`, `local.zsh` and `~/.gitconfig.local` templates if missing | no |
| `run_onchange_after_13-install-cfs.sh.tmpl` | on change of `cfs` | `cfs` | Downloads CodeFusion Studio, checks `cfs.sha256`, installs it silently | for apt prerequisites |
| `run_onchange_after_11-install-gh.sh.tmpl` | on change | none | gh ≥ `gh.minVersion` (apt repo, distro package or tarball), then `gh.extensions` | if available |
| `run_onchange_before_20-install-mise.sh.tmpl` | on change of `mise` in `tools.yaml` | none | mise `mise.version` into `~/.local/bin`, checked against the pinned sha256; a newer mise is left alone | no |
| `run_once_after_29-install-ohmyzsh.sh` | once | none | Oh My Zsh plus 4 custom plugins | no |
| `run_once_after_14-install-texlive.sh.tmpl` | once | `texlive` | TeX Live `texlive.year` / `texlive.scheme` | yes |
| `run_once_before_00-fix-home-ownership.sh` | once, first | none | `sudo chown -R` on `~/.local` and `~/.config` only if another user owns files there (some container images) | only then |
| `run_after_12-install-git-source.sh.tmpl` | **always** | `gitSource` | `scripts/install-git-from-source`; rebuilds only when the version differs | yes |
| `run_onchange_after_41-configure-cfs.sh.tmpl` | on change of `cfs` | `cfs`, Linux | CFS VS Code extension in the VS Code server, MCP port settings, `cfs-debug` in Claude Code, debug-probe udev rule | for the udev rule |
| `run_onchange_after_40-configure-ai-approval-policy.sh` | on change | none | Merges the [pull request approval policy](../explanation/security-model.md#github-publication-requires-approval) into each VS Code settings file it finds (Machine and User) | no |
| `run_onchange_after_32-install-claude-research.sh.tmpl` | on change of `claudeResearch` | `claudeResearch` | `arxiv` MCP server, ADI CodeFusion Studio marketplace and the `cfs-skills` and `huggingface-skills` plugins in Claude Code (user scope) | no |
| `run_onchange_after_42-enable-ghostty-service.sh.tmpl` | on change | `ghostty`, not in a container | `systemctl --user enable` Ghostty's unit | no |
| `run_onchange_after_10-install-packages.sh.tmpl` | on change | `ghostty`, `aiTooling` | `pacman -S --needed` unzip (and ghostty, stow) on Arch; on apt systems only `stow` (`aiTooling`) | yes |
| `run_onchange_after_31-install-external-skills.sh.tmpl` | on change of `externalSkills` | `aiTooling` | `gh skill install … --scope user` for each entry (gh 2.90+) | no |
| `run_onchange_after_20-install-mise-tools.sh.tmpl` | on change of `mise/config.toml` or an enabled `conf.d` file | none | `mise install --yes` with your gh token (uv, bun, pixi, fzf, Neovim, cim, plus the enabled sets), then `tldr --update`; fails the apply if the install fails | no |
| `run_once_after_21-migrate-standalone-installs.sh.tmpl` | once | none | Removes the pre-mise copies of uv, bun, pixi, fzf (`~/.fzf`), Neovim (`/opt/nvim-linux-*`), cim, fastfetch and the Copilot CLI, each only once mise provides it | for `/opt` |
| `run_onchange_after_30-install-uv-tools.sh.tmpl` | on change of `uvTools` | none | `uv tool install` / `upgrade` for each entry | no |
| `run_once_after_91-install-repo-hooks.sh.tmpl` | once | none | `prek install --prepare-hooks` in this checkout | no |
| `run_once_after_92-set-devcontainer-shell.sh.tmpl` | once | `facts.isContainer` | VS Code terminal profile set to zsh (the `exec zsh` hook in `~/.bashrc` comes from `modify_dot_bashrc`) | no |
| `run_once_after_50-set-login-shell.sh` | once | Linux | `chsh` to zsh (adds it to `/etc/shells`) | yes |

## Useful commands

```bash
chezmoi apply --dry-run --verbose     # show what would run, without running it
chezmoi state dump --format=yaml      # see which run_once/onchange scripts chezmoi remembers
chezmoi execute-template < home/.chezmoiscripts/run_onchange_after_20-install-mise-tools.sh.tmpl | bash   # run one script by hand
```

To make **one** `run_once_` script run again, change its content (even a comment), or run it by hand as shown above. `chezmoi state delete-bucket --bucket=scriptState` makes **every** script run again on the next apply.
