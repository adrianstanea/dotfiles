# chezmoi scripts

Every script in `home/.chezmoiscripts/`, in the order chezmoi runs them: `before_` scripts, then files, then `after_` scripts; the two-digit number fixes the order within each group. Gates read the merged flags from the `features` template and the detected machine `facts`; a disabled script renders empty and chezmoi skips it. Each script is idempotent and reports "already installed" or "up to date" when there is nothing to do.

**When it runs again:** *once* = only the first time on a machine (or after its content changes); *on change* = whenever its rendered content changes (the content includes the data it uses); *always* = on every `chezmoi apply`.

| Script | Runs | Gate | Does | Needs sudo |
| --- | --- | --- | --- | --- |
| `run_once_after_90-create-local-settings.sh` | once | none | Creates the untracked `~/.zshrc.secrets`, `local.zsh` and `~/.gitconfig.local` templates if missing | no |
| `run_onchange_before_20-install-mise.sh.tmpl` | on change of `mise` in `tools.yaml` | none | mise `mise.version` into `~/.local/bin`, checked against the pinned sha256; a newer mise is left alone | no |
| `run_onchange_before_30-provision.sh.tmpl` | on change of the Ansible vars or any file under `ansible/` | none | `scripts/provision`: the Ansible playbook below | yes (asks once) |
| `run_once_before_00-fix-home-ownership.sh` | once, first | none | `sudo chown -R` on `~/.local` and `~/.config` only if another user owns files there (some container images) | only then |
| `run_onchange_after_41-configure-cfs.sh.tmpl` | on change of `cfs` | `cfs`, Linux | CFS VS Code extension in the VS Code server, MCP port settings, `cfs-debug` in Claude Code | no |
| `run_onchange_after_40-configure-ai-approval-policy.sh.tmpl` | on change of the embedded Python helper | none | Merges the [pull request approval policy](../explanation/security-model.md#github-publication-requires-approval) into each VS Code settings file it finds (Machine and User) | no |
| `run_onchange_after_32-install-claude-research.sh.tmpl` | on change of `claudeResearch` | `claudeResearch` | `arxiv` MCP server, ADI CodeFusion Studio marketplace and the `cfs-skills` and `huggingface-skills` plugins in Claude Code (user scope) | no |
| `run_onchange_after_31-install-external-skills.sh.tmpl` | on change of `externalSkills` | `aiTooling` | `gh skill install … --scope user` for each entry (gh 2.90+) | no |
| `run_onchange_after_20-install-mise-tools.sh.tmpl` | on change of `mise/config.toml` or an enabled `conf.d` file | none | `mise install --yes` with your gh token (uv, bun, pixi, fzf, Neovim, tree-sitter, cim, plus the enabled sets), then `tldr --update`; fails the apply if the install fails | no |
| `run_once_after_21-migrate-standalone-installs.sh.tmpl` | once | none | Removes the pre-mise copies of uv, bun, pixi, fzf (`~/.fzf`), Neovim (`/opt/nvim-linux-*`), cim, fastfetch and the Copilot CLI, each only once mise provides it | for `/opt` |
| `run_onchange_after_30-install-uv-tools.sh.tmpl` | on change of `uvTools` | none | `uv tool install` / `upgrade` for each entry | no |
| `run_once_after_91-install-repo-hooks.sh.tmpl` | once | none | `prek install --prepare-hooks` in this checkout | no |
| `run_once_after_92-set-devcontainer-shell.sh.tmpl` | once | `facts.isContainer` | VS Code terminal profile set to zsh (the `exec zsh` hook in `~/.bashrc` comes from `modify_dot_bashrc`) | no |
| `run_onchange_after_60-set-default-apps.sh.tmpl` | on change | `desktopApps`, not in containers | Default PDF, image and video applications through `xdg-mime` | no |

## System provisioning (Ansible)

Everything that needs root runs as one Ansible playbook, `ansible/site.yml`, started by `run_onchange_before_30-provision.sh.tmpl` through `scripts/provision`. That script installs the pinned `ansible.core` with uv and the collections pinned in `ansible/requirements.yml`, then runs the playbook as you. Only tasks marked `become` use sudo. It asks for the sudo password once (`--ask-become-pass`), or uses `SUDO_ASKPASS` when there is no terminal; root (most containers) needs no password. Without root or `sudo` it warns and skips. Its vars are rendered by chezmoi (`.chezmoitemplates/ansible-vars.json`): the `features`, the `facts` and the pins from `.chezmoidata`.

| Role | Gate | Does | Runs as |
| --- | --- | --- | --- |
| `packages` | none | zsh and unzip; compilers, clangd, clang-format and lldb (`devTools`); gcc (`rustTools`); Okular, mpv, Gwenview, Obsidian and cmus (`desktopApps`); stow (`aiTooling`); ghostty (`ghostty`) and bind (`dnsTools`) on Arch, failing elsewhere | root |
| `shell` | none | Adds zsh to `/etc/shells` and makes it the login shell | root |
| `gh` | none | gh from GitHub's apt repository (key pinned by sha256) or the distribution; upgraded below `gh.minVersion`; installs `gh.extensions` once `gh auth login` is done | root, extensions as you |
| `git_source` | `gitSource` | Builds Git `gitSource.version` (sha256-checked tarball) into `gitSource.prefix`; installs Rust with the pinned rustup-init into `~/.cargo` when cargo is missing | build as you, `make install` as root |
| `udev` | `cfs`, not in a container | Debug-probe rule `/etc/udev/rules.d/60-adi-debug-probes.rules` from `cfs.debugProbes`; adds you to `plugdev` and `dialout` | root |
| `cfs` | `cfs` | Downloads CodeFusion Studio (checked against `cfs.sha256`) and installs it silently into `~/analog/cfs/<version>` | you; apt prerequisites as root |
| `texlive` | `texlive` | TeX Live `texlive.year` / `texlive.scheme` into `~/.local/texlive/<year>` (installer signature and sha512 checked) | you |
| `services` | `ghostty`, not in a container | Enables Ghostty's systemd user unit | you |

Each role checks the current state first, so a second run reports `changed=0`. Run it by hand with `mise run provision`; extra arguments go to `ansible-playbook`:

```bash
mise run provision --check --diff     # preview
mise run provision --tags gh          # one role
```

## Useful commands

```bash
chezmoi apply --dry-run --verbose     # show what would run, without running it
chezmoi state dump --format=yaml      # see which run_once/onchange scripts chezmoi remembers
chezmoi execute-template < home/.chezmoiscripts/run_onchange_after_20-install-mise-tools.sh.tmpl | bash   # run one script by hand
```

To make **one** `run_once_` script run again, change its content (even a comment), or run it by hand as shown above. `chezmoi state delete-bucket --bucket=scriptState` makes **every** script run again on the next apply.
