-- Edit .ipynb files as Python scripts with "# %%" cell markers, through the
-- jupytext command. Saving updates the existing notebook, so cell outputs and
-- metadata stay. No sibling files are read or written, and the notebook is only
-- replaced after jupytext succeeds.
if vim.fn.executable "jupytext" ~= 1 then
  return
end

local group = vim.api.nvim_create_augroup("UserNotebook", { clear = true })

local function mtime(path)
  local stat = vim.uv.fs_stat(path)
  return stat and (stat.mtime.sec .. "." .. stat.mtime.nsec) or ""
end

local function fail(message)
  vim.notify("notebook: " .. message, vim.log.levels.ERROR)
end

local function write(buf, source, target)
  local own = target == source
  if own and vim.v.cmdbang == 0 and mtime(source) ~= vim.b[buf].notebook_mtime then
    return fail "the file changed on disk; reload with :e! or overwrite with :w!"
  end

  local tmp = target .. ".nvim-tmp.ipynb"
  local args = { "jupytext", "--from", "py:percent", "--to", "ipynb", "--output", tmp }
  if vim.uv.fs_stat(source) then
    assert(vim.uv.fs_copyfile(source, tmp))
    table.insert(args, "--update") -- keeps outputs
  end
  local text = table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n") .. "\n"
  table.insert(args, "-")
  local result = vim.system(args, { stdin = text, text = true }):wait()

  if result.code ~= 0 or not vim.uv.fs_rename(tmp, target) then
    vim.uv.fs_unlink(tmp)
    return fail("not saved: " .. (result.stderr or ""))
  end
  if own then
    vim.b[buf].notebook_mtime = mtime(source)
    vim.bo[buf].modified = false
  end
  vim.api.nvim_echo({ { ('"%s" written'):format(vim.fn.fnamemodify(target, ":~:.")) } }, false, {})
end

vim.api.nvim_create_autocmd("BufReadCmd", {
  group = group,
  pattern = "*.ipynb",
  callback = function(args)
    local buf, path = args.buf, vim.fn.fnamemodify(args.match, ":p")
    local exists = vim.uv.fs_stat(path) ~= nil
    local lines, filetype = { "# %%", "" }, "python"

    if exists then
      local result = vim.system({ "jupytext", "--to", "py:percent", "--output", "-", path }, { text = true }):wait()
      local ok, notebook = pcall(vim.json.decode, table.concat(vim.fn.readfile(path), "\n"))
      local language = ok and vim.tbl_get(notebook, "metadata", "kernelspec", "language")
      if result.code == 0 and (not language or language == "python") then
        lines = vim.split((result.stdout:gsub("\n$", "")), "\n")
      else
        -- Not convertible: show the JSON and leave normal saving in place.
        lines, filetype = vim.fn.readfile(path), "json"
      end
    end

    local undolevels = vim.bo[buf].undolevels
    vim.bo[buf].undolevels = -1
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    vim.bo[buf].undolevels = undolevels
    vim.bo[buf].modified = false
    -- BufReadCmd skips BufReadPost, which plugins wait for before attaching.
    -- Set the filetype afterwards: detection would call an .ipynb file JSON.
    vim.api.nvim_exec_autocmds("BufReadPost", { buffer = buf, modeline = false })
    vim.bo[buf].filetype = filetype

    if filetype == "python" then
      vim.b[buf].notebook_mtime = mtime(path)
      vim.api.nvim_clear_autocmds { group = group, buffer = buf, event = "BufWriteCmd" }
      vim.api.nvim_create_autocmd("BufWriteCmd", {
        group = group,
        buffer = buf,
        callback = function(event)
          write(buf, path, vim.fn.fnamemodify(event.match, ":p"))
        end,
      })
    end
  end,
})
