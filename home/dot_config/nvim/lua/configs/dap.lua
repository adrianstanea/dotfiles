local dap, dapui = require "dap", require "dapui"
dapui.setup()

dap.listeners.before.attach.dapui_config = dapui.open
dap.listeners.before.launch.dapui_config = dapui.open
dap.listeners.before.event_terminated.dapui_config = dapui.close
dap.listeners.before.event_exited.dapui_config = dapui.close

-- Debian and Ubuntu may only ship versioned names (lldb-dap-18).
local lldb = vim.fn.exepath "lldb-dap"
for version = 25, 18, -1 do
  if lldb == "" then
    lldb = vim.fn.exepath("lldb-dap-" .. version)
  end
end

if lldb ~= "" then
  dap.adapters.lldb = { type = "executable", command = lldb, name = "lldb" }
  dap.configurations.cpp = {
    {
      name = "Launch executable",
      type = "lldb",
      request = "launch",
      program = function()
        return vim.fn.input("Executable: ", vim.fn.getcwd() .. "/build/", "file")
      end,
      cwd = "${workspaceFolder}",
    },
  }
  dap.configurations.c = dap.configurations.cpp
end

if vim.fn.executable "debugpy-adapter" == 1 then
  require("dap-python").setup "debugpy-adapter"
end
