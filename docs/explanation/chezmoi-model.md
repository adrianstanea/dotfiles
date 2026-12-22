# How chezmoi manages this repository

## Source and target

[chezmoi](https://www.chezmoi.io) separates **source state** (this repository) from **target state** (your home directory). `chezmoi apply` computes what each target file should be and writes only the differences. Your home directory never holds symlinks into the repository, as GNU Stow (which this repo used before) would do. Files in `~` are real, generated copies.

This has three consequences you'll notice:

1. **Edit the source, not `~`.** A direct edit to `~/.zshrc` is drift. chezmoi notices it and asks before overwriting it.
2. **Files can differ between machines** without branches. A `.tmpl` file is rendered per machine with data such as the OS, architecture, feature flags and `.chezmoidata`. `~/.gitconfig`, for example, is built from `github.yaml`.
3. **`chezmoi diff` is a preview of the truth.** It shows exactly what `apply` would change, which makes changes reviewable.

`.chezmoiroot` points chezmoi at `home/`, so the repository root can hold tooling (`install`, `scripts/`, `docs/`, CI) that never lands in `~`.

## Data flows one way

```text
.chezmoi.toml.tmpl ──init──▶ ~/.config/chezmoi/chezmoi.toml   (per machine: feature flags, githubDefault)
.chezmoidata/*.yaml ─────────────────────────────┐              (shared: accounts, versions, tool lists)
                                                 ▼
home/**/*.tmpl, run_*.tmpl ──render──▶ files in ~ and scripts that run
```

Shared facts (accounts, versions) live in `.chezmoidata`. Per-machine choices live in `chezmoi.toml`. Templates combine the two. Secrets live in neither: they stay in untracked files (see [Security model](security-model.md)).

## Scripts instead of a package manager

chezmoi does not install software. Installation is done by `run_` scripts, and their prefix decides when they run:

- `run_once_`: once per machine. Good for bootstrap steps whose result doesn't change, such as setting the login shell.
- `run_onchange_`: whenever the **rendered** script changes. Putting a version, a list or a file checksum into the script makes "bump the version" or "add a tool" re-run exactly that installer. `run_onchange_after_20-install-mise-tools.sh.tmpl` includes the sha256 of each mise config file for this reason.
- `run_`: every time. Only the Git-from-source check uses this, because it compares the installed version against upstream.
- `before_` / `after_`: ordering around file writes. Shell hooks and the mise installer are written first, then `after_` scripts use them.

Every script is written to be **idempotent** and to **exit 0 when offline**, so `chezmoi apply` is always safe to re-run.

## Why features are flags, not branches

One branch serves WSL2, Arch desktops and throwaway dev containers. Expensive or platform-specific parts (TeX Live, CodeFusion Studio, Arch packages) are opt-in flags. Cheap, broadly useful parts (the CLI toolset, fastfetch) are opt-out. `install` uses the defaults, so a dev container needs no interaction.

## Further reading

- [chezmoi: concepts](https://www.chezmoi.io/reference/concepts/)
- [Manage machine-to-machine differences](https://www.chezmoi.io/user-guide/manage-machine-to-machine-differences/)
- [Use scripts to perform actions](https://www.chezmoi.io/user-guide/use-scripts-to-perform-actions/)
