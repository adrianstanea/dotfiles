return {
  formatters_by_ft = {
    bash = { "shfmt" },
    css = { "prettier" },
    html = { "prettier" },
    javascript = { "prettier" },
    javascriptreact = { "prettier" },
    just = { "just" },
    typescript = { "prettier" },
    typescriptreact = { "prettier" },
    ["yaml.ansible"] = { "prettier" },
    c = { "clang-format" },
    cmake = { "gersemi" },
    cpp = { "clang-format" },
    json = { "prettier" },
    jsonc = { "prettier" },
    lua = { "stylua" },
    markdown = { "prettier" },
    python = { "ruff_organize_imports", "ruff_format" },
    rust = { "rustfmt" },
    sh = { "shfmt" },
    toml = { "tombi" },
    yaml = { "prettier" },
  },

  default_format_opts = { lsp_format = "fallback" },

  format_on_save = function(bufnr)
    if vim.g.disable_autoformat then
      return
    end
    -- Without a project style, clang-format would rewrite files to LLVM style.
    local ft = vim.bo[bufnr].filetype
    if (ft == "c" or ft == "cpp") and not vim.fs.root(bufnr, { ".clang-format", "_clang-format" }) then
      return
    end
    return { timeout_ms = 1000 }
  end,
}
