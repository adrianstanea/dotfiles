local nvlsp = require "nvchad.configs.lspconfig"
nvlsp.defaults()

-- NvChad turns semantic tokens off; clangd, rust-analyzer and basedpyright
-- use them to highlight what Tree-sitter cannot know (macros, types, members).
vim.lsp.config("*", { on_init = function() end })

-- Let clangd ask cross-compilers for their system headers (Zephyr SDK, CFS,
-- Maxim SDK, distro toolchains). This runs the matched compiler, so only vendor
-- install directories are listed, never project trees.
local home = vim.env.HOME
local query_drivers = table.concat({
  home .. "/analog/**/bin/*-gcc",
  home .. "/analog/**/bin/*-g++",
  home .. "/MaximSDK/Tools/**/bin/*-gcc",
  home .. "/MaximSDK/Tools/**/bin/*-g++",
  "/opt/zephyr-sdk*/**/bin/*-gcc",
  "/opt/zephyr-sdk*/**/bin/*-g++",
  "/usr/bin/*-none-*-g*",
}, ",")

vim.lsp.config("clangd", {
  cmd = {
    "clangd",
    "--background-index",
    "--clang-tidy",
    "--header-insertion=iwyu",
    "--completion-style=detailed",
    "--function-arg-placeholders=1",
    "--query-driver=" .. query_drivers,
  },
})

vim.lsp.config("basedpyright", {
  settings = {
    basedpyright = {
      disableOrganizeImports = true, -- ruff does this
      analysis = { typeCheckingMode = "standard" },
    },
  },
  -- Use the active virtualenv, or the project's .venv (uv's default).
  before_init = function(_, config)
    local venv = vim.env.VIRTUAL_ENV or (config.root_dir and config.root_dir .. "/.venv")
    if venv and vim.uv.fs_stat(venv .. "/bin/python") then
      config.settings =
        vim.tbl_deep_extend("force", config.settings, { python = { pythonPath = venv .. "/bin/python" } })
    end
  end,
})

-- basedpyright provides hover; ruff only lints, formats and fixes.
vim.lsp.config("ruff", {
  on_attach = function(client)
    client.server_capabilities.hoverProvider = false
  end,
})

-- The Astro server needs a TypeScript library. Prefer the project's; without
-- node_modules, use the copy installed alongside the server.
vim.lsp.config("astro", {
  before_init = function(_, config)
    local tsdk = require("lspconfig.util").get_typescript_server_path(config.root_dir)
    if tsdk == "" then
      -- <install>/node_modules/.bin/astro-ls, or a mise shim when the shell is not activated.
      local data = vim.env.MISE_DATA_DIR or (vim.env.HOME .. "/.local/share/mise")
      for _, install in ipairs {
        vim.fs.dirname(vim.fs.dirname(vim.fs.dirname(vim.fn.exepath "astro-ls"))),
        data .. "/installs/npm-astrojs-language-server/latest",
      } do
        local pattern = install .. "/node_modules/.mise/typescript@*/node_modules/typescript/lib"
        tsdk = vim.fn.glob(pattern, true, true)[1] or ""
        if tsdk ~= "" then
          break
        end
      end
    end
    config.init_options.typescript.tsdk = tsdk
  end,
})

local has_schemastore, schemastore = pcall(require, "schemastore")
if has_schemastore then
  vim.lsp.config("jsonls", {
    settings = { json = { schemas = schemastore.json.schemas(), validate = { enable = true } } },
  })
  vim.lsp.config("yamlls", {
    settings = {
      yaml = {
        schemaStore = { enable = false, url = "" },
        schemas = schemastore.yaml.schemas(),
      },
    },
  })
end

-- server name = executable. Only enable what this machine has, so a minimal
-- install opens files without errors. rust-analyzer is run by rustaceanvim.
local servers = {
  bashls = "bash-language-server",
  ansiblels = "ansible-language-server",
  astro = "astro-ls",
  basedpyright = "basedpyright-langserver",
  clangd = "clangd",
  cssls = "vscode-css-language-server",
  docker_language_server = "docker-language-server",
  html = "vscode-html-language-server",
  jsonls = "vscode-json-language-server",
  just = "just-lsp",
  marksman = "marksman",
  neocmake = "neocmakelsp",
  ruff = "ruff",
  texlab = "texlab",
  tombi = "tombi",
  vtsls = "vtsls",
  yamlls = "yaml-language-server",
}

for server, executable in pairs(servers) do
  if vim.fn.executable(executable) == 1 then
    vim.lsp.enable(server)
  end
end
