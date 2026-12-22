# Why mise manages the CLI tools

## The problem

Twenty-odd single-binary tools each have their own release naming, archive layout, checksum format and upgrade story. Writing one chezmoi installer per tool, as was done for the Copilot CLI and fastfetch, means about 50 lines of shell each, and twenty of them to maintain. Distro packages are often years old (Kali, Debian), differ between distros, and need sudo, which dev containers may not have.

## What mise brings

[mise](https://mise.jdx.dev) is one binary that installs tools from several backends. Most tools here come from the **aqua** registry, which knows each project's release assets and verifies their checksums (and signatures, where the project publishes them). The whole toolset is then **declarative**: core tools in `~/.config/mise/config.toml`, optional sets in `~/.config/mise/conf.d/` (chezmoi deploys each set only when its feature flag is on):

- **Adding a tool** is one line. The chezmoi installer notices that a config file's checksum changed and runs `mise install`.
- **No sudo, no system changes.** Everything lives in `~/.local/share/mise`, so dev containers and WSL behave the same.
- **Per-project versions** come for free (`mise.toml`, `.nvmrc`), which is why mise also replaced nvm. One version manager instead of two, and no lazy-load wrappers.
- **Uninstalling** is deleting a line and running `mise prune`.

## What stays outside mise, and why

| Tool | Reason |
| --- | --- |
| zsh, Git from source, CodeFusion Studio, TeX Live | Need root or the system package manager: the Ansible playbook in `ansible/` |
| Oh My Zsh and plugins | Plain zsh files, not binaries: chezmoi externals at pinned commits |
| gh | Uses its official apt repository where possible, so it updates with the system; the `gh` Ansible role manages its repository and minimum version |
| Git | Built from source into `/usr/local` for the newest version system-wide |

uv, bun, Pixi, fzf, Neovim, cim, fastfetch and the Copilot CLI used to have their own installers (vendor `curl | sh` scripts, a git clone, a tarball in `/opt`). They moved to mise so that every user-level binary is checksum-verified and upgraded the same way. Bash and other non-zsh shells find them through the mise shims, which `~/.bashrc` puts on `PATH` (`modify_dot_bashrc`).

New single-binary tools should go into mise unless one of these reasons applies.

## `latest` and reproducibility

The global config uses `latest`, which is resolved **at install time**. Two machines set up months apart can have different versions. That is a deliberate trade: personal tooling benefits from staying current, and `mise upgrade` is explicit. Projects that need reproducibility pin versions in their own `mise.toml`, which overrides the global one inside the project.
