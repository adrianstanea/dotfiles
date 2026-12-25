return {
  {
    "neovim/nvim-lspconfig",
    dependencies = { "b0o/SchemaStore.nvim" },
    config = function()
      require "configs.lspconfig"
    end,
  },

  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    cmd = "ConformInfo",
    opts = require "configs.conform",
  },

  {
    "mfussenegger/nvim-lint",
    event = "User FilePost",
    config = function()
      require "configs.lint"
    end,
  },

  {
    "nvim-treesitter/nvim-treesitter",
    lazy = false, -- the main branch does not support lazy-loading
    opts = {
      ensure_installed = {
        "astro",
        "bash",
        "bibtex",
        "css",
        "devicetree",
        "gotmpl",
        "html",
        "ini",
        "javascript",
        "jinja",
        "just",
        "kconfig",
        "linkerscript",
        "mermaid",
        "requirements",
        "tsx",
        "typescript",
        "xml",
        "c",
        "cmake",
        "cpp",
        "diff",
        "dockerfile",
        "git_rebase",
        "gitcommit",
        "gitignore",
        "json",
        "lua",
        "luadoc",
        "make",
        "markdown",
        "markdown_inline",
        "ninja",
        "printf",
        "python",
        "rust",
        "toml",
        "vim",
        "vimdoc",
        "yaml",
      },
    },
    config = function(_, opts)
      require("nvim-treesitter").setup(opts)
      if vim.fn.executable "tree-sitter" == 1 then
        require("nvim-treesitter").install(opts.ensure_installed) -- skips installed parsers
      end
    end,
  },

  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    opts = {},
    keys = {
      { "<leader>qq", "<cmd>Trouble diagnostics toggle<cr>", desc = "diagnostics (project)" },
      { "<leader>qb", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "diagnostics (buffer)" },
      { "<leader>qs", "<cmd>Trouble symbols toggle focus=false<cr>", desc = "symbols outline" },
      { "<leader>qf", "<cmd>Trouble qflist toggle<cr>", desc = "quickfix list" },
    },
  },

  {
    "lewis6991/gitsigns.nvim",
    opts = {
      on_attach = function(bufnr)
        local gs = require "gitsigns"
        local function map(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
        end
        map("n", "]c", function()
          if vim.wo.diff then
            vim.cmd.normal { "]c", bang = true }
          else
            gs.nav_hunk "next"
          end
        end, "git next hunk")
        map("n", "[c", function()
          if vim.wo.diff then
            vim.cmd.normal { "[c", bang = true }
          else
            gs.nav_hunk "prev"
          end
        end, "git previous hunk")
        map("n", "<leader>gp", gs.preview_hunk, "git preview hunk")
        map("n", "<leader>gs", gs.stage_hunk, "git stage/unstage hunk")
        map("n", "<leader>gr", gs.reset_hunk, "git reset hunk")
        map("n", "<leader>gb", gs.blame_line, "git blame line")
        map("n", "<leader>gd", gs.diffthis, "git diff file")
      end,
    },
  },
}
