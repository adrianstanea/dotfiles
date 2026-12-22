# Add, upgrade or remove a CLI tool

The CLI toolset is declared in one file, `home/dot_config/mise/config.toml`, and installed by mise. See [Why mise manages the CLI tools](../explanation/tool-management.md) for the background.

## Add a tool

1. Find its mise name:

   ```bash
   mise registry ripgrep
   ```

   ```text
   ripgrep     aqua:BurntSushi/ripgrep cargo:ripgrep
   ```

   Prefer tools whose first backend is `aqua:`, because aqua verifies checksums.

2. Add it to `home/dot_config/mise/config.toml` in the source repository:

   ```toml
   ripgrep = "latest"
   ```

3. Apply:

   ```bash
   chezmoi apply
   ```

   The tool list is part of the installer's checksum, so `run_onchange_after_20-install-mise-tools.sh.tmpl` runs again and installs only the new tool.

4. If the tool needs a shell hook or aliases, add a guarded block to `home/dot_config/zsh/45-cli-tools.zsh`:

   ```zsh
   if (( $+commands[ripgrep] )); then
     ...
   fi
   ```

5. Add a row to [CLI tools](../reference/cli-tools.md).

To try a tool without adding it, use `mise exec ripgrep -- rg --version`, or `mise use -g ripgrep`. The second form writes to `~/.config/mise/config.toml`; copy that change into the source, or `chezmoi apply` will revert it.

## Upgrade

```bash
mise upgrade              # everything
mise upgrade lazygit      # one tool
mise outdated             # see what would change
```

Upgrade the mise binary itself with `mise self-update`.

## Pin a version

```toml
jj = "0.47"               # newest 0.47.x
node = "24"               # a major version instead of "lts"
```

## Remove a tool

1. Delete its line from `home/dot_config/mise/config.toml` and any block in `45-cli-tools.zsh`.
2. `chezmoi apply`, then `mise prune` to delete versions that are no longer referenced.

## Tools that are not in mise

Some tools have their own installers because they need special handling: zsh, Oh My Zsh, fzf, Neovim, uv, Pixi, bun, gh, the Copilot CLI, cim and fastfetch. The table in [chezmoi scripts](../reference/chezmoi-scripts.md) shows where each comes from. Python CLI tools go in `uvTools` in `home/.chezmoidata/tools.yaml`:

```yaml
uvTools:
  - name: ruff
```

## If installation hits a rate limit

The installer passes your `gh` token to mise to avoid GitHub's 60 requests/hour anonymous limit. If gh is not logged in, run `gh auth login`, then `mise install`.
