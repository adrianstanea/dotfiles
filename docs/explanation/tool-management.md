# Why mise manages the CLI tools

## The problem

Twenty-odd single-binary tools each have their own release naming, archive layout, checksum format and upgrade story. Writing one chezmoi installer per tool, as was done for the Copilot CLI and fastfetch, means about 50 lines of shell each, and twenty of them to maintain. Distro packages are often years old (Kali, Debian), differ between distros, and need sudo, which dev containers may not have.

## What mise brings

[mise](https://mise.jdx.dev) is one binary that installs tools from several backends. Most tools here come from the **aqua** registry, which knows each project's release assets and verifies their checksums (and signatures, where the project publishes them). The whole toolset is then **one declarative file**, `~/.config/mise/config.toml`:

- **Adding a tool** is one line. The chezmoi installer notices that the file's checksum changed and runs `mise install`.
- **No sudo, no system changes.** Everything lives in `~/.local/share/mise`, so dev containers and WSL behave the same.
- **Per-project versions** come for free (`mise.toml`, `.nvmrc`), which is why mise also replaced nvm. One version manager instead of two, and no lazy-load wrappers.
- **Uninstalling** is deleting a line and running `mise prune`.

## What stays outside mise, and why

| Tool | Reason |
| --- | --- |
| zsh, Oh My Zsh | Needed before the shell config can work; system-level |
| fzf | The Oh My Zsh fzf plugin expects `~/.fzf` |
| Neovim | Must work in any shell, including root and bash in containers, so it's linked into `/usr/local/bin` |
| uv | Manages Python and Python tools itself, and is needed by the pre-commit installer early on |
| bun, gh, Copilot CLI, cim, fastfetch | Older dedicated installers (gh also uses its official apt repository, the Copilot CLI and cim have vendor installers); they work and are cheap to keep |
| Git | Built from source into `/usr/local` for the newest version system-wide |

New single-binary tools should go into mise unless one of these reasons applies.

## `latest` and reproducibility

The global config uses `latest`, which is resolved **at install time**. Two machines set up months apart can have different versions. That is a deliberate trade: personal tooling benefits from staying current, and `mise upgrade` is explicit. Projects that need reproducibility pin versions in their own `mise.toml`, which overrides the global one inside the project.
