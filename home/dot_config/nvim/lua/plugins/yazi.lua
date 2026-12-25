return {
  -- yazi in a floating window. Renames and moves made there update open buffers
  -- and notify the language servers. :checkhealth yazi verifies the setup.
  {
    "mikavilpas/yazi.nvim",
    version = "*",
    cond = vim.fn.executable "yazi" == 1,
    dependencies = { "nvim-lua/plenary.nvim" },
    cmd = "Yazi",
    -- stylua: ignore
    keys = {
      { "<leader>-", "<cmd>Yazi<cr>", mode = { "n", "v" }, desc = "yazi at current file" },
      { "<leader>cw", "<cmd>Yazi cwd<cr>", desc = "yazi in working directory" },
      { "<c-up>", "<cmd>Yazi toggle<cr>", desc = "yazi resume last session" },
    },
    -- The defaults are kept: nvim-tree still opens directories.
    opts = {},
  },

  -- Search and replace across files; Ctrl-g inside yazi uses it.
  { "MagicDuck/grug-far.nvim", cmd = "GrugFar", opts = {} },
}
