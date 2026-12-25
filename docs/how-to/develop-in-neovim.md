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

## Embedded C (Zephyr, CodeFusion Studio, Maxim SDK)

1. Activate the SDK in the shell first (`zephyr-env`, `cfs-env` or `maxim-env`, see [activate SDK environments](activate-sdk-environments.md)), then start Neovim from that shell.
2. Build once so `compile_commands.json` exists. Zephyr writes `build/compile_commands.json`, which clangd finds by itself. For Make-based projects, record it with [bear](https://github.com/rizsotto/Bear) or write a `compile_flags.txt`.
3. clangd asks the cross-compiler for its headers. It is only allowed to run compilers under `~/analog`, `~/MaximSDK`, `/opt/zephyr-sdk*` and `/usr/bin/*-none-*`; add other locations to `query_drivers` in `lua/configs/lspconfig.lua`. Never add a project directory, because clangd executes what matches.

If clangd reports unknown compiler flags, remove them in the project's `.clangd`:

```yaml
CompileFlags:
  Remove: [-fno-reorder-functions, -mfp16-format=ieee]
```

## Tests

`<leader>tt` runs the test under the cursor, `<leader>tT` the whole file, `<leader>ts` shows the tree. Python tests run with pytest from the project's `.venv`; Rust tests run through rust-analyzer. For CMake projects use `:CMakeRunTest`.

## Ansible

YAML under `roles/`, `ansible/` or `playbooks/` is treated as Ansible: module and option completion, and ansible-lint diagnostics. For another layout, run `:set ft=yaml.ansible`.

## LaTeX

Needs the `texlive` feature. Open the main `.tex` file and press `\ll`; the output goes to `build/`, as `~/.config/latexmk/latexmkrc` says. `\lv` opens the PDF in Okular at the current line when Okular is installed (`desktopApps`), otherwise in the system viewer. To jump back from the PDF, set Okular's editor under *Settings > Editor*.

## Web

vtsls uses the project's TypeScript when `node_modules` has one. Formatting Astro files with prettier needs `prettier-plugin-astro` in the project, so they are formatted by the language server instead.

## direnv

A project's `.envrc` is loaded into Neovim, so language servers see its variables. Run `direnv allow` once in the shell; `:DirenvExport` reloads.

## Jupyter notebooks

Open an `.ipynb` file and it appears as a Python script, with each cell starting at `# %%` (`# %% [markdown]` for text). Keep the header comment at the top. Saving writes the notebook back:

- Outputs, cell IDs and metadata are kept. An edited cell keeps its **old** output until you run it again.
- If the file changed on disk (for example Jupyter saved it), `:w` refuses. `:e!` reloads, `:w!` overwrites.
- If the conversion fails, the notebook is left as it was and the buffer stays modified.

Notebooks are not formatted on save and cells are not run from Neovim; use Jupyter or VS Code for that. A notebook for another language opens as JSON.

## Claude Code

`<leader>ic` opens Claude in a side panel, using the `claude` CLI and its login. Claude can see open files and diagnostics once connected and shows its edits as diffs: `<leader>ia` accepts, `<leader>id` rejects. Nothing is started until you use one of the keys, and the cursor selection is not shared automatically; send it with `<leader>is`. In a project whose contents must not leave the machine, do not start it.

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
