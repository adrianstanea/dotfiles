return {
  -- Rust: runs rust-analyzer itself; do not also enable it through lspconfig.
  {
    "mrcjkb/rustaceanvim",
    version = "^9",
    lazy = false, -- the plugin lazy-loads itself
    init = function()
      vim.g.rustaceanvim = {
        server = {
          default_settings = {
            ["rust-analyzer"] = { check = { command = "clippy" } },
          },
        },
      }
    end,
  },

  -- C and C++ with CMake: configure, build, run, debug. Links
  -- compile_commands.json into the project root for clangd.
  {
    "Civitasv/cmake-tools.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    ft = { "c", "cpp", "cmake" },
    cmd = { "CMakeGenerate", "CMakeBuild", "CMakeRun", "CMakeDebug" },
    opts = { cmake_dap_configuration = { name = "cpp", type = "lldb", request = "launch" } },
    keys = {
      { "<leader>cg", "<cmd>CMakeGenerate<cr>", desc = "cmake generate" },
      { "<leader>cb", "<cmd>CMakeBuild<cr>", desc = "cmake build" },
      { "<leader>cr", "<cmd>CMakeRun<cr>", desc = "cmake run" },
      { "<leader>cd", "<cmd>CMakeDebug<cr>", desc = "cmake debug" },
      { "<leader>ct", "<cmd>CMakeSelectBuildTarget<cr>", desc = "cmake select target" },
      { "<leader>cs", "<cmd>LspClangdSwitchSourceHeader<cr>", desc = "switch source/header" },
    },
  },
}
