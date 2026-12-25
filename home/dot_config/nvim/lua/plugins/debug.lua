return {
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      "rcarriga/nvim-dap-ui",
      "nvim-neotest/nvim-nio",
      "mfussenegger/nvim-dap-python",
    },
    config = function()
      require "configs.dap"
    end,
    -- stylua: ignore
    keys = {
      { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "debug breakpoint" },
      { "<leader>dc", function() require("dap").continue() end, desc = "debug start/continue" },
      { "<leader>do", function() require("dap").step_over() end, desc = "debug step over" },
      { "<leader>di", function() require("dap").step_into() end, desc = "debug step into" },
      { "<leader>dO", function() require("dap").step_out() end, desc = "debug step out" },
      { "<leader>dt", function() require("dap").terminate() end, desc = "debug terminate" },
      { "<leader>du", function() require("dapui").toggle() end, desc = "debug UI" },
    },
  },
}
