--
-- KITTY RUNNER
--
-- Each nvim owns one runner, tracked by kitty window id, shown as a bar
-- along the bottom edge of the tab (requires kitty's splits layout).

local config = require("kitty-runner.config")

local M = {}

local whole_command
local runner_id

local function kitty(args)
  local result = vim.system(vim.list_extend({ "kitty", "@" }, args), { text = true }):wait()
  return result.code == 0, vim.trim(result.code == 0 and result.stdout or result.stderr)
end

local function window_lines(ids)
  local match = "id:" .. table.concat(ids, " or id:")
  local ok, out = kitty({ "ls", "--match=" .. match })
  local lines = {}
  if not ok then return lines end
  for _, os_window in ipairs(vim.json.decode(out)) do
    for _, tab in ipairs(os_window.tabs) do
      for _, window in ipairs(tab.windows) do
        lines[tostring(window.id)] = window.lines
      end
    end
  end
  return lines
end

local function resize_to_bar(nvim_id)
  local lines = window_lines({ runner_id, nvim_id })
  local runner, above = lines[runner_id], lines[nvim_id]
  if not (runner and above) then return end
  local target = math.max(1, math.floor((runner + above) * config.runner_height + 0.5))
  kitty({ "resize-window", "--match=id:" .. runner_id, "--axis=vertical", "--increment=" .. (target - runner) })
end

function M.is_window()
  if runner_id and not kitty({ "ls", "--match=id:" .. runner_id }) then
    runner_id = nil
  end
  return runner_id ~= nil
end

function M.open_runner()
  if M.is_window() then return end
  local nvim_id = vim.env.KITTY_WINDOW_ID
  local ok, id = kitty({
    "launch", "--type=window", "--title=runner:" .. nvim_id,
    "--location=hsplit", "--next-to=id:" .. nvim_id,
    "--env=KITTYRUNNER=1", "--cwd=" .. vim.fn.getcwd(),
  })
  if not ok then
    vim.notify("Could not open the kitty runner: " .. id, vim.log.levels.ERROR)
    return
  end
  runner_id = id
  kitty({ "action", "--match=id:" .. runner_id, "layout_action", "move_to_screen_edge", "bottom" })
  resize_to_bar(nvim_id)
  kitty({ "focus-window", "--match=id:" .. nvim_id })
end

local function open_and_or_send(command)
  M.open_runner()
  if runner_id then
    kitty({ "send-text", "--match=id:" .. runner_id, "--", command })
  end
end

local function prepare_command(region)
  local lines
  if region[1] == 0 then
    lines = vim.api.nvim_buf_get_lines(
      0,
      vim.api.nvim_win_get_cursor(0)[1] - 1,
      vim.api.nvim_win_get_cursor(0)[1],
      true
    )
  else
    lines = vim.api.nvim_buf_get_lines(0, region[1] - 1, region[2], true)
  end
  return table.concat(lines, "\r") .. "\r"
end

function M.send_command(command)
  open_and_or_send(command .. "\r")
end

function M.run_command(region)
  whole_command = prepare_command(region)
  vim.cmd([[delm <>]])
  open_and_or_send(whole_command)
end

function M.re_run_command()
  if whole_command then
    open_and_or_send(whole_command)
  end
end

function M.prompt_run_command()
  vim.fn.inputsave()
  local command = vim.fn.input("Command: ")
  vim.fn.inputrestore()
  whole_command = command .. "\r"
  open_and_or_send(whole_command)
end

function M.kill_runner()
  if M.is_window() then
    kitty({ "close-window", "--match=id:" .. runner_id })
    runner_id = nil
  end
end

function M.clear_runner()
  if M.is_window() then
    kitty({ "send-text", "--match=id:" .. runner_id, "--", "clear\r" })
  end
end

return M
