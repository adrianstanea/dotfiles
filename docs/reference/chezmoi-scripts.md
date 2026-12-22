# chezmoi scripts

Every installer in `home/`, in the order chezmoi runs them: `before_` scripts, then the rest alphabetically while files are written, then `after_` scripts. Each script is idempotent and reports "already installed" or "up to date" when there is nothing to do.

**When it runs again:** *once* = only the first time on a machine (or after its content changes); *on change* = whenever its rendered content changes (the content includes the data it uses); *always* = on every `chezmoi apply`.

| Script | Runs | Gate | Does | Needs sudo |
| --- | --- | --- | --- | --- |
| `run_once_before_install-zsh.sh` | once, first | none | Installs zsh (apt, dnf, pacman, zypper, apk) | yes |
| `run_once_create-local-settings.sh` | once | none | Creates the untracked `~/.zshrc.secrets`, `local.zsh` and `~/.gitconfig.local` templates if missing | no |
| `run_once_install-bun.sh` | once | none | Installs the required `unzip` package, then bun into `~/.bun` | only if `unzip` is missing |
| `run_onchange_install-cfs.sh.tmpl` | on change of `cfs` | `cfs` | Downloads CodeFusion Studio, checks `cfs.sha256`, installs it silently | for apt prerequisites |
| `run_once_install-cim.sh` | once | none | cim into `~/.local/bin`; lists missing prerequisites | no |
| `run_onchange_install-copilot-cli.sh.tmpl` | on change | `copilotCli` | Latest Copilot CLI, checksum verified | no |
| `run_onchange_install-fastfetch.sh.tmpl` | on change | `fastfetch` | Latest fastfetch, sha256 from the GitHub release digest | no |
| `run_once_install-fzf.sh` | once | none | Clones fzf into `~/.fzf` and runs its installer | no |
| `run_onchange_install-gh.sh.tmpl` | on change | none | gh ≥ `gh.minVersion` (apt repo, distro package or tarball), then `gh.extensions` | if available |
| `run_onchange_install-mise.sh.tmpl` | on change | `cliTools` | Latest mise into `~/.local/bin`, checked against `SHASUMS256.txt` | no |
| `run_once_install-nvim.sh.tmpl` | once | Linux | Neovim release into `/opt`, linked from `/usr/local/bin/nvim` | yes |
| `run_once_install-ohmyzsh.sh` | once | none | Oh My Zsh plus 4 custom plugins | no |
| `run_once_install-pixi.sh` | once | none | Pixi into `~/.pixi` without modifying shell files | no |
| `run_once_install-texlive.sh.tmpl` | once | `texlive` | TeX Live `texlive.year` / `texlive.scheme` | yes |
| `run_once_before_00-fix-home-ownership.sh` | once, first | none | `sudo chown -R` on `~/.local` and `~/.config` only if another user owns files there (some container images) | only then |
| `run_once_install-uv.sh` | once | none | uv into `~/.local/bin` | no |
| `run_after_install-git-source.sh.tmpl` | **always** | `gitSource` | `scripts/install-git-from-source`; rebuilds only when the version differs | yes |
| `run_onchange_after_configure-cfs.sh.tmpl` | on change of `cfs` | `cfs`, Linux | CFS VS Code extension in the VS Code server, MCP port settings, `cfs-debug` in Claude Code, debug-probe udev rule | for the udev rule |
| `run_onchange_after_configure-ai-approval-policy.sh` | on change | none | Merges the [pull request approval policy](../explanation/security-model.md#github-publication-requires-approval) into each VS Code settings file it finds (Machine and User) | no |
| `run_onchange_after_install-claude-research.sh.tmpl` | on change of `claudeResearch` | `claudeResearch` | `arxiv` MCP server, ADI CodeFusion Studio marketplace and the `cfs-skills` and `huggingface-skills` plugins in Claude Code (user scope) | no |
| `run_onchange_after_enable-ghostty-service.sh.tmpl` | on change | `ghosttyService` | `systemctl --user enable` Ghostty's unit | no |
| `run_onchange_after_install-extra-packages.sh.tmpl` | on change | `ghostty`, `zsh`, `unzip`, `aiTooling` | `pacman -S --needed` on Arch; on apt systems only `stow` (`aiTooling`) | yes |
| `run_onchange_after_install-external-skills.sh.tmpl` | on change of `externalSkills` | `aiTooling` | `gh skill install … --scope user` for each entry (gh 2.90+) | no |
| `run_onchange_after_install-mise-tools.sh.tmpl` | on change of `mise/config.toml` | `cliTools` | `mise install --yes` with your gh token, then `tldr --update` | no |
| `run_onchange_after_install-uv-tools.sh.tmpl` | on change of `uvTools` | none | `uv tool install` / `upgrade` for each entry | no |
| `run_once_after_install-repo-hooks.sh.tmpl` | once | none | `prek install --prepare-hooks` in this checkout | no |
| `run_once_after_set-devcontainer-shell.sh` | once | in a container | `exec zsh` hook in `~/.bashrc` and VS Code terminal profile | no |
| `run_once_after_set-login-shell.sh` | once | Linux | `chsh` to zsh (adds it to `/etc/shells`) | yes |

## Useful commands

```bash
chezmoi apply --dry-run --verbose     # show what would run, without running it
chezmoi state dump --format=yaml      # see which run_once/onchange scripts chezmoi remembers
chezmoi execute-template < home/run_onchange_install-fastfetch.sh.tmpl | bash   # run one script by hand
```

To make **one** `run_once_` script run again, change its content (even a comment), or run it by hand as shown above. `chezmoi state delete-bucket --bucket=scriptState` makes **every** script run again on the next apply.
