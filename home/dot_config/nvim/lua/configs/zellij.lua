-- Ctrl-h/j/k/l move between splits, and on to the next zellij pane from the
-- outermost split. Zellij's side is in ~/.config/zellij/config.kdl.
if not vim.env.ZELLIJ then
  return
end

for key, direction in pairs { h = "left", j = "down", k = "up", l = "right" } do
  vim.keymap.set("n", "<C-" .. key .. ">", function()
    local window = vim.api.nvim_get_current_win()
    vim.cmd.wincmd(key)
    if window == vim.api.nvim_get_current_win() then
      -- Left and right carry on to the neighbouring tab, as in zellij itself.
      local action = (key == "h" or key == "l") and "move-focus-or-tab" or "move-focus"
      vim.system { "zellij", "action", action, direction }
    end
  end, { desc = "switch window or zellij pane " .. direction })
end
