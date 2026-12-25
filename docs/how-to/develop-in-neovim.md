# Develop in Neovim

Recipes per language. Keys and the tool table are in the [Neovim reference](../reference/neovim.md).

## First start on a machine

1. Turn on the `devTools` and `cliTools` features ([how-to](toggle-features.md)) and run `chezmoi apply`.
2. Start `nvim`. lazy.nvim installs the plugins and the Tree-sitter parsers; wait for it to finish.
3. Run `:Lazy restore` to get the versions pinned in `lazy-lock.json`, then restart.
4. Run `:checkhealth vim.lsp` in a source file to see what attached.

Icons need a [Nerd Font](https://www.nerdfonts.com) in the terminal. Ghostty has one built in.

## C++ with CMake

Needs the `cmakeTools` feature as well as `devTools`.

1. Open a file in the project root: `nvim src/main.cpp`.
2. `<leader>cg` configures. Pick a kit or preset if asked. This links `compile_commands.json` into the project root, which clangd needs for include paths and flags.
3. `<leader>cb` builds, `<leader>ct` chooses the target, `<leader>cr` runs it.
4. Set a breakpoint with `<leader>db`, then `<leader>cd` to debug.

Without CMake, generate `compile_commands.json` with your build system or write a `compile_flags.txt`.

Add a `.clang-format` (for example `BasedOnStyle: Google`) to format on save. Without one, files are left alone; `<leader>fm` still formats on demand. A `.clang-tidy` file selects the checks.

## Python

1. Create the environment in the project: `uv venv && uv sync` (or `uv venv && uv pip install ...`).
2. Open Neovim in the project. basedpyright uses `$VIRTUAL_ENV`, else `.venv` in the project root.
3. Saving sorts imports and formats with ruff. `gra` offers ruff fixes.
4. To debug, set a breakpoint and press `<leader>dc`, then pick a launch configuration.

Project settings belong in `pyproject.toml` (`[tool.ruff]`, `[tool.basedpyright]`).

## Rust

Needs the `rustTools` feature; debugging also needs `devTools` for lldb-dap.

1. Open any `.rs` file in a Cargo project. rust-analyzer indexes it first, which can take a while.
2. `:RustLsp runnables` runs a binary or test, `:RustLsp debuggables` debugs one.
3. `:RustLsp expandMacro`, `:RustLsp explainError` and `:RustLsp openCargo` cover the other common needs.

Clippy runs on save. The toolchain is managed by mise; a project's `rust-toolchain.toml` overrides it.

## YAML and JSON

Schemas come from [SchemaStore](https://www.schemastore.org) by file name, so `package.json`, GitHub workflows and Compose files complete and validate without setup. For another file, add a first line:

```yaml
# yaml-language-server: $schema=https://example.com/schema.json
```

## Docker and Docker Compose

Files named `Dockerfile`, `compose.yaml`, `docker-compose.yml` or `compose.<name>.yaml` are recognised. hadolint reports Dockerfile problems on open and save.

## Bash

bashls gives completion, go to definition and shellcheck warnings. shfmt formats on save and follows `.editorconfig`. zsh files are highlighted but not linted or formatted.

## Format on save

On by default. `<leader>tf` turns it off for the session, for example while editing someone else's project. `:ConformInfo` shows which formatter runs.

## Update plugins and keep the versions

1. `:Lazy update`, restart, and check that things still work.
2. Copy the new lockfile into the repository:

   ```bash
   chezmoi re-add ~/.config/nvim/lazy-lock.json
   ```

3. Commit it. Other machines run `:Lazy restore`.

## Add a language

1. Add the server to `home/dot_config/mise/conf.d/dev-tools.toml`.
2. Add `server = "executable"` to the table in `lua/configs/lspconfig.lua`.
3. Add a formatter in `lua/configs/conform.lua` and a parser in `lua/plugins/init.lua`.
4. `chezmoi apply`, restart Neovim.

## Move from the old NvChad clone

Earlier versions cloned the NvChad starter into `~/.config/nvim`. Move it aside before applying, and keep it until you are happy:

```bash
mv ~/.config/nvim ~/.config/nvim.bak
chezmoi apply
```
