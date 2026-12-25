return {
  -- Claude Code inside Neovim, using the claude CLI. It starts only when one of
  -- these keys is used, and shares a selection or file only when you send it.
  {
    "coder/claudecode.nvim",
    cond = vim.fn.executable "claude" == 1,
    cmd = { "ClaudeCode", "ClaudeCodeFocus", "ClaudeCodeSend", "ClaudeCodeAdd", "ClaudeCodeStart" },
    opts = {
      track_selection = false, -- do not stream the cursor selection
      terminal = { provider = "native" },
    },
    keys = {
      { "<leader>ic", "<cmd>ClaudeCode<cr>", desc = "claude toggle" },
      { "<leader>if", "<cmd>ClaudeCodeFocus<cr>", desc = "claude focus" },
      { "<leader>ir", "<cmd>ClaudeCode --resume<cr>", desc = "claude resume" },
      { "<leader>ib", "<cmd>ClaudeCodeAdd %<cr>", desc = "claude add this file" },
      { "<leader>is", "<cmd>ClaudeCodeSend<cr>", mode = "v", desc = "claude send selection" },
      { "<leader>ia", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "claude accept diff" },
      { "<leader>id", "<cmd>ClaudeCodeDiffDeny<cr>", desc = "claude reject diff" },
    },
  },
}
