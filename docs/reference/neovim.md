# Neovim

[Neovim](https://neovim.io) with [NvChad](https://nvchad.com) v2.5. The configuration is `home/dot_config/nvim/`, applied to `~/.config/nvim`. For language workflows see [Develop in Neovim](../how-to/develop-in-neovim.md).

The leader key is **Space**. Press it and wait: which-key lists what can follow. `<leader>ch` opens NvChad's cheat sheet and `<leader>wK` lists every mapping.

## Cheat sheet

### Files, search and buffers

| Keys | Action |
| --- | --- |
| `<leader>ff` / `<leader>fa` | Find files / include hidden and ignored files |
| `<leader>fw` | Search text in the project (live grep) |
| `<leader>fz` | Search in the current file |
| `<leader>fb` / `<leader>fo` | Open buffers / recent files |
| `<leader>fh` / `<leader>ma` | Help pages / marks |
| `Ctrl-n` / `<leader>e` | Toggle / focus the file tree (inside it, `g?` lists its keys) |
| `Tab` / `Shift-Tab` | Next / previous buffer |
| `<leader>x` / `<leader>b` | Close buffer / new buffer |
| `Ctrl-h/j/k/l` | Move between windows |

### Pinned files (harpoon)

| Keys | Action |
| --- | --- |
| `<leader>a` | Pin this file |
| `<leader>j` | Show and edit the pinned list |
| `<leader>1` to `<leader>4` | Jump to a pinned file |

### Editing

| Keys | Action |
| --- | --- |
| `;` | Command line (same as `:`) |
| `jk` | Leave insert mode |
| `Ctrl-s` / `Ctrl-c` | Save / copy the whole file |
| `<leader>/` or `gcc`, `gc` | Toggle comment |
| `<leader>fm` | Format the file or selection |
| `<leader>tf` | Toggle format on save |
| `Ctrl-b` / `Ctrl-e` (insert) | Start / end of line |
| `Ctrl-h/j/k/l` (insert) | Move the cursor |
| `Enter`, `Tab`, `Shift-Tab` | Accept, next, previous completion item |
| `Ctrl-Space` / `Ctrl-e` (menu open) | Show / hide completion |

### Code navigation (LSP)

| Keys | Action |
| --- | --- |
| `gd` / `gD` | Definition / declaration |
| `grr` / `gri` / `grt` | References / implementations / type definition |
| `K` | Hover documentation |
| `Ctrl-s` (insert) | Signature help |
| `<leader>ra` or `grn` | Rename symbol |
| `gra` | Code action (quick fix) |
| `gO` | Symbols in this file |
| `<leader>ti` | Toggle inlay hints |

### Diagnostics

| Keys | Action |
| --- | --- |
| `]d` / `[d` | Next / previous diagnostic |
| `Ctrl-w d` | Show the diagnostic under the cursor |
| `<leader>qq` / `<leader>qb` | Problem list for the project / this file |
| `<leader>qs` | Symbol outline |
| `<leader>qf` | Quickfix list |

### Git

| Keys | Action |
| --- | --- |
| `]c` / `[c` | Next / previous changed hunk |
| `<leader>gp` / `<leader>gs` / `<leader>gr` | Preview / stage (or unstage) / reset the hunk |
| `<leader>gb` / `<leader>gd` | Blame the line / diff the file |
| `<leader>gt` / `<leader>cm` | Changed files / commit history |
| `<leader>gg` | lazygit in a floating terminal (when installed) |

### Splits and zellij panes

`Ctrl-h/j/k/l` moves between splits. Inside zellij, the same keys carry on to the next pane from the outermost split (`lua/configs/zellij.lua`). See [Tutorial 5](../tutorials/05-work-in-zellij-yazi-nvim.md) for the cases where zellij does not recognise Neovim.

### Files (yazi)

| Keys | Action |
| --- | --- |
| `<leader>-` | yazi at the current file |
| `<leader>cw` | yazi in Neovim's working directory |
| `Ctrl-Up` | Resume the last yazi session |
| `:GrugFar` | Search and replace across files |

Inside the yazi window:

| Keys | Action |
| --- | --- |
| `Enter` | Open the file |
| `Ctrl-v` / `Ctrl-x` / `Ctrl-t` | Open in a vertical split / horizontal split / tab |
| `Ctrl-q` | Send the selection to the quickfix list |
| `Ctrl-s` / `Ctrl-g` | Grep / search and replace in this directory or the selection |
| `Ctrl-y` | Copy the relative path |
| `Ctrl-\` | Make this Neovim's working directory |
| `Tab` | Jump between the open buffers |
| `F1` | Help |

These keys are handled by Neovim and never reach yazi. `nvim-tree` stays the project sidebar and still opens directories.

### CMake (C, C++ and CMake files)

| Keys | Action |
| --- | --- |
| `<leader>cg` | Configure (`CMakeGenerate`) |
| `<leader>cb` | Build |
| `<leader>cr` | Run |
| `<leader>cd` | Debug |
| `<leader>ct` | Choose the build target |
| `<leader>cs` | Switch between source and header |

### Debugging

| Keys | Action |
| --- | --- |
| `<leader>db` | Toggle breakpoint |
| `<leader>dc` | Start or continue |
| `<leader>do` / `<leader>di` / `<leader>dO` | Step over / into / out |
| `<leader>dt` | Stop |
| `<leader>du` | Toggle the debugger panels |

### Tests (Python and Rust)

| Keys | Action |
| --- | --- |
| `<leader>tt` / `<leader>tT` | Run the nearest test / the file |
| `<leader>td` | Debug the nearest test |
| `<leader>ts` / `<leader>to` | Test tree / output |

### LaTeX (`.tex` files)

The LaTeX leader is `\`.

| Keys | Action |
| --- | --- |
| `\ll` | Start or stop continuous compilation |
| `\lv` | Open the PDF at this line |
| `\le` | Errors and warnings |
| `\lt` | Table of contents |
| `\lc` | Remove auxiliary files |

### Claude Code

| Keys | Action |
| --- | --- |
| `<leader>ic` / `<leader>if` | Toggle / focus the Claude panel |
| `<leader>ir` | Resume an earlier session |
| `<leader>ib` | Add this file to the conversation |
| `<leader>is` (visual) | Send the selection |
| `<leader>ia` / `<leader>id` | Accept / reject a proposed change |

### Terminals and appearance

| Keys | Action |
| --- | --- |
| `Alt-i` / `Alt-h` / `Alt-v` | Toggle a floating / horizontal / vertical terminal |
| `<leader>h` / `<leader>v` | New horizontal / vertical terminal |
| `Ctrl-x` | Leave terminal mode |
| `<leader>th` | Theme picker |
| `<leader>n` / `<leader>rn` | Toggle line numbers / relative numbers |

## Language support

A server, formatter or linter is used only when its program is installed, so a machine without `devTools` opens the same files without errors. mise tools come from `~/.config/mise/conf.d/`: `dev-tools.toml` (`devTools`), plus `rust.toml` (`rustTools`) and `cmake.toml` (`cmakeTools`).

| Files | Language server | Formatter | Lint / debug | Comes from |
| --- | --- | --- | --- | --- |
| C, C++ | clangd (with clang-tidy) | clang-format, only with a `.clang-format` | lldb-dap | system packages |
| CMake | neocmakelsp | gersemi | | mise (`cmakeTools`) |
| Python | basedpyright, ruff | ruff (imports and format) | debugpy | mise |
| Rust | rust-analyzer through rustaceanvim, with clippy | rustfmt | lldb-dap | mise (`rustTools`); lldb-dap from `devTools` |
| YAML | yamlls with SchemaStore | prettier | actionlint for GitHub workflows | mise |
| JSON | jsonls with SchemaStore | prettier | | mise |
| Dockerfile | docker-language-server | from the server | hadolint | mise |
| Compose | docker-language-server, yamlls | prettier | | mise |
| Bash, sh | bashls | shfmt | shellcheck | mise (shellcheck: `cliTools`) |
| TOML | tombi | tombi | | mise |
| Markdown | marksman | prettier | | mise |
| Lua | lua_ls | stylua | | mise |
| Ansible (`roles/`, `ansible/`, `playbooks/`) | ansible-language-server | prettier | ansible-lint | mise |
| TypeScript, JavaScript | vtsls | prettier | | mise |
| Astro | astro-ls | from the server | | mise |
| LaTeX | texlab, with VimTeX | | latexmk | `texlive` feature; texlab from mise |
| Jupyter notebooks (`.ipynb`) | basedpyright, ruff | | jupytext | mise |
| justfile | just-lsp | `just` | | mise (`just`: `cliTools`) |
| HTML, CSS | vscode servers | from the server | | mise |

System packages for C and C++ (compiler, clangd, clang-format, clang-tidy, lldb) are installed by Ansible from `packages_dev` in `ansible/roles/packages/defaults/main.yml`.

Highlighting only, without a language server: devicetree, Kconfig, linker scripts, Jinja (`.j2`), chezmoi templates (`.tmpl` in a chezmoi source tree), requirements files, BibTeX, Mermaid, INI and XML.

## Plugins

| Plugin | Purpose | Learn more |
| --- | --- | --- |
| NvChad, ui, base46 | Theme, statusline, buffer line, terminals | [NvChad docs](https://nvchad.com/docs/quickstart/install) |
| lazy.nvim | Plugin manager (`:Lazy`) | [lazy.nvim](https://lazy.folke.io) |
| nvim-lspconfig | Language server definitions | [README](https://github.com/neovim/nvim-lspconfig) |
| nvim-treesitter | Highlighting parsers | [README](https://github.com/nvim-treesitter/nvim-treesitter) |
| blink.cmp, LuaSnip | Completion and snippets | [blink.cmp](https://cmp.saghen.dev) |
| conform.nvim | Formatting | [README](https://github.com/stevearc/conform.nvim) |
| nvim-lint | Extra linters | [README](https://github.com/mfussenegger/nvim-lint) |
| telescope.nvim | Fuzzy finder | [README](https://github.com/nvim-telescope/telescope.nvim) |
| nvim-tree | File tree | [README](https://github.com/nvim-tree/nvim-tree.lua) |
| gitsigns.nvim | Git hunks | [README](https://github.com/lewis6991/gitsigns.nvim) |
| trouble.nvim | Problem and symbol lists | [README](https://github.com/folke/trouble.nvim) |
| rustaceanvim | Rust | [README](https://github.com/mrcjkb/rustaceanvim) |
| cmake-tools.nvim | CMake projects | [README](https://github.com/Civitasv/cmake-tools.nvim) |
| nvim-dap, dap-ui, dap-python | Debugging | [nvim-dap](https://github.com/mfussenegger/nvim-dap) |
| [yazi.nvim](https://github.com/mikavilpas/yazi.nvim) | yazi in a floating window | [keymaps](https://github.com/mikavilpas/yazi.nvim#%EF%B8%8F-keybindings) |
| grug-far.nvim | Search and replace across files | [README](https://github.com/MagicDuck/grug-far.nvim) |
| SchemaStore.nvim | JSON and YAML schemas | [README](https://github.com/b0o/SchemaStore.nvim) |
| VimTeX | LaTeX editing and compiling | [README](https://github.com/lervag/vimtex) |
| harpoon (`harpoon2`) | Pinned files | [README](https://github.com/ThePrimeagen/harpoon/tree/harpoon2) |
| neotest, neotest-python | Test runner | [README](https://github.com/nvim-neotest/neotest) |
| direnv.vim | Loads `.envrc` into Neovim | [README](https://github.com/direnv/direnv.vim) |
| claudecode.nvim | Claude Code inside Neovim | [README](https://github.com/coder/claudecode.nvim) |

## Maintenance commands

| Command | Does |
| --- | --- |
| `:Lazy` | Plugin status; `U` updates |
| `:Lazy restore` | Install the versions in `lazy-lock.json` |
| `:TSUpdate` | Update parsers |
| `:checkhealth` | Diagnose problems |
| `:checkhealth vim.lsp` | Which servers are enabled and attached |
| `:ConformInfo` | Which formatter applies to this file, and why |
| `mise upgrade` | Upgrade the servers and tools |

## Files

| File | Holds |
| --- | --- |
| `lua/chadrc.lua` | Theme and NvChad UI options |
| `lua/options.lua` | Editor options and Compose file detection |
| `lua/mappings.lua` | Personal keymaps |
| `lua/plugins/` | Plugin specs (`init.lua` general, `languages.lua` Rust and CMake, `workflow.lua` LaTeX, tests, pinned files and direnv, `ai.lua` Claude Code, `debug.lua`) |
| `lua/configs/` | Language servers, formatters, linters, debuggers, notebooks, zellij navigation |
| `lazy-lock.json` | Pinned plugin versions |
