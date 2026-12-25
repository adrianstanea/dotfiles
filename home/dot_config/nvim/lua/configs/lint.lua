-- Linters that no language server covers. bashls already runs shellcheck.
local lint = require "lint"

local function run(args)
  local name = vim.api.nvim_buf_get_name(args.buf)
  local linters = {}
  if vim.bo[args.buf].filetype == "dockerfile" then
    linters = { "hadolint" }
  elseif name:match "/%.github/workflows/[^/]+%.ya?ml$" then
    linters = { "actionlint" }
  end
  for _, linter in ipairs(linters) do
    if vim.fn.executable(linter) == 1 then
      lint.try_lint(linter)
    end
  end
end

vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost" }, {
  group = vim.api.nvim_create_augroup("UserLint", { clear = true }),
  callback = run,
})
run { buf = vim.api.nvim_get_current_buf() }
