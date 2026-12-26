require "nvchad.mappings"
require "configs.zellij"

local map = vim.keymap.set

map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>")

if vim.fn.executable "lazygit" == 1 then
  map("n", "<leader>gg", function()
    require("nvchad.term").toggle { pos = "float", id = "lazygit", cmd = "lazygit" }
  end, { desc = "git lazygit" })
end

map("n", "<leader>tf", function()
  vim.g.disable_autoformat = not vim.g.disable_autoformat
  vim.notify("Format on save " .. (vim.g.disable_autoformat and "off" or "on"))
end, { desc = "toggle format on save" })

map("n", "<leader>ti", function()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end, { desc = "toggle inlay hints" })
