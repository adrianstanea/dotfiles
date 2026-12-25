return {
  -- LaTeX: compile with latexmk, jump between source and PDF. Reads latexmkrc.
  {
    "lervag/vimtex",
    cond = vim.fn.executable "latexmk" == 1,
    lazy = false, -- inverse search needs it loaded
    init = function()
      vim.g.vimtex_quickfix_open_on_warning = 0
      -- Okular jumps to the current line, and back with Shift-click.
      if vim.fn.executable "okular" == 1 then
        vim.g.vimtex_view_general_viewer = "okular"
        vim.g.vimtex_view_general_options = "--unique file:@pdf\\#src:@line@tex"
      end
    end,
  },

  -- Load a project's .envrc into Neovim, so servers and tasks see it.
  { "direnv/direnv.vim", cond = vim.fn.executable "direnv" == 1, lazy = false },

  -- Pin a few files per project and jump between them.
  {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      require("harpoon"):setup()
    end,
    -- stylua: ignore
    keys = {
      { "<leader>a", function() require("harpoon"):list():add() end, desc = "harpoon add file" },
      { "<leader>j", function() local h = require "harpoon" h.ui:toggle_quick_menu(h:list()) end, desc = "harpoon menu" },
      { "<leader>1", function() require("harpoon"):list():select(1) end, desc = "harpoon file 1" },
      { "<leader>2", function() require("harpoon"):list():select(2) end, desc = "harpoon file 2" },
      { "<leader>3", function() require("harpoon"):list():select(3) end, desc = "harpoon file 3" },
      { "<leader>4", function() require("harpoon"):list():select(4) end, desc = "harpoon file 4" },
    },
  },

  -- Run and debug tests from the editor (pytest and unittest, cargo).
  {
    "nvim-neotest/neotest",
    dependencies = {
      "nvim-neotest/nvim-nio",
      "nvim-lua/plenary.nvim",
      "nvim-neotest/neotest-python",
    },
    config = function()
      require("neotest").setup {
        adapters = {
          require "neotest-python" { dap = { justMyCode = false } },
          require "rustaceanvim.neotest",
        },
      }
    end,
    -- stylua: ignore
    keys = {
      { "<leader>tt", function() require("neotest").run.run() end, desc = "test nearest" },
      { "<leader>tT", function() require("neotest").run.run(vim.fn.expand "%") end, desc = "test file" },
      { "<leader>td", function() require("neotest").run.run { strategy = "dap" } end, desc = "test debug nearest" },
      { "<leader>ts", function() require("neotest").summary.toggle() end, desc = "test summary" },
      { "<leader>to", function() require("neotest").output.open { enter = true } end, desc = "test output" },
    },
  },
}
