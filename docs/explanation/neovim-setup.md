# Why Neovim is set up this way

The configuration started as the [NvChad starter](https://github.com/NvChad/starter), cloned into `~/.config/nvim` by chezmoi. Changes made there, such as the theme, lived only on one machine, and no language server or Tree-sitter CLI was installed. The configuration now lives in `home/dot_config/nvim/`, and NvChad is one of its plugins. NvChad's [install guide](https://nvchad.com/docs/quickstart/install) supports this: the starter is meant to become your own configuration.

## Tools come from mise, not Mason

Mason is the usual choice in NvChad. Here the servers, formatters and debug adapters are declared in `conf.d/dev-tools.toml` like every other tool, so they are reviewed, installed and upgraded one way ([tool management](tool-management.md)). Mason is still installed for trying something out. The C and C++ toolchain comes from distribution packages, so clangd matches the system compiler and headers.

## A missing tool is not an error

Each language server is enabled only if its program exists, and plugins that need `latexmk`, `direnv`, `yazi` or `claude` load only when it is there. A minimal machine or container opens the same files with less help and no error messages.

## Plugin versions are pinned

`lazy-lock.json` records the commit of every plugin. `:Lazy restore` reproduces it on another machine; after `:Lazy update`, `chezmoi re-add` records the new versions ([how-to](../how-to/develop-in-neovim.md#update-plugins-and-keep-the-versions)).

## Choices that differ from the defaults

- **Semantic highlighting is on.** NvChad turns it off; clangd, rust-analyzer and basedpyright use it to mark what a parser cannot know.
- **clang-format runs on save only with a `.clang-format`**, so that opening third-party code does not restyle it.
- **Notebooks use a small local handler** (`lua/configs/notebook.lua`), not jupytext.nvim. Reading that plugin's source showed two ways to lose work: a `.py` file with the notebook's name replaces its contents, and a failed conversion still marks the buffer saved. The handler calls `jupytext --update`, writes a temporary file and replaces the notebook only on success.
- **Rust is configured by rustaceanvim**, so `rust_analyzer` is not enabled through nvim-lspconfig.

## Checking a change

Start Neovim from a terminal, open one file of each affected language and run `:checkhealth vim.lsp`. A headless start is not enough: NvChad enables language servers only after a UI attaches. For formatting, `:ConformInfo` shows what applies to the file.
