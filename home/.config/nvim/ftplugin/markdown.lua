local function herdr(...)
  local result = vim.system({ "herdr", "pane", ... }, { text = true }):wait()
  if result.code ~= 0 then
    error(vim.trim(result.stderr), 0)
  end
  return result.stdout
end

-- mddog draws images, which Neovim's terminal cannot show, so it runs in a herdr pane beside Neovim
local function preview()
  local file = vim.api.nvim_buf_get_name(0)
  if file == "" then
    return vim.notify("No file in this buffer", vim.log.levels.WARN)
  end
  if not vim.env.HERDR_PANE_ID then
    return vim.notify("Markdown preview needs herdr", vim.log.levels.WARN)
  end
  vim.cmd("silent update")
  local ok, err = pcall(function()
    local split = vim.json.decode(herdr("split", "--current", "--direction", "right", "--no-focus"))
    herdr("run", split.result.pane.pane_id, "mdd " .. vim.fn.shellescape(file) .. " && exit")
  end)
  if not ok then
    vim.notify(err, vim.log.levels.ERROR, { title = "Markdown Preview" })
  end
end

vim.keymap.set("n", "<leader>cp", preview, { buffer = true, desc = "Markdown Preview" })
