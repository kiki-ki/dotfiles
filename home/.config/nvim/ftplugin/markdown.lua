local function run(...)
  local result = vim.system({ ... }, { text = true }):wait()
  assert(result.code == 0, result.stderr)
  return vim.trim(result.stdout)
end

local function split_herdr(command)
  local split = vim.json.decode(run("herdr", "pane", "split", "--current", "--direction", "right", "--no-focus"))
  run("herdr", "pane", "run", split.result.pane.pane_id, command)
end

-- Found by tty, because "front window" can be another window when Neovim is in the quick terminal
local function split_ghostty(command)
  local tty = "/dev/" .. run("ps", "-o", "tty=", "-p", tostring(vim.uv.os_getppid()))
  local script = [[
    on run {ttyPath, shellInput}
      tell application "Ghostty"
        set current to first terminal whose tty is ttyPath
        set config to new surface configuration
        set initial input of config to shellInput & linefeed
        split current direction right with configuration config
        focus current
      end tell
    end run
  ]]
  run("osascript", "-e", script, tty, command)
end

-- mddog draws images, which Neovim's terminal cannot show, so it runs in a split beside Neovim
local function preview()
  local file = vim.api.nvim_buf_get_name(0)
  if file == "" then
    return vim.notify("No file in this buffer", vim.log.levels.WARN)
  end
  local split = vim.env.HERDR_PANE_ID and split_herdr or vim.env.TERM_PROGRAM == "ghostty" and split_ghostty
  if not split then
    return vim.notify("Markdown preview needs herdr or Ghostty", vim.log.levels.WARN)
  end
  vim.cmd("silent update")
  split("mdd " .. vim.fn.shellescape(file) .. " && exit")
end

vim.keymap.set("n", "<leader>cp", preview, { buffer = true, desc = "Markdown Preview" })
