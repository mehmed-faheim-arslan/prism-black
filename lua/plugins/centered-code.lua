local api = vim.api
local view

local function toggle()
  if Snacks.zen.win and Snacks.zen.win:valid() then
    vim.notify("Leave Zen Mode first with <leader>uz")
    return
  end
  if view and view:valid() then
    view:close()
    return
  end
  if vim.bo.buftype ~= "" or api.nvim_win_get_config(0).relative ~= "" or vim.fn.winlayout()[1] ~= "leaf" then
    return
  end

  local parent = api.nvim_get_current_win()
  local function height()
    return api.nvim_win_get_height(parent)
  end
  local function row()
    return api.nvim_win_get_position(parent)[1]
  end
  local gutter = vim.fn.getwininfo(parent)[1].textoff
  local win = Snacks.win({
    buf = api.nvim_get_current_buf(),
    enter = true,
    minimal = false,
    fixbuf = false,
    keys = { q = false },
    w = { snacks_main = true },
    wo = { winhighlight = "NormalFloat:Normal" },
    border = "none",
    zindex = 30,
    row = row,
    height = height,
    width = function()
      return math.min(vim.o.columns, 100 + gutter)
    end,
    backdrop = { transparent = false, blend = 0, win = { row = row, height = height } },
  })
  view = win

  -- Keep the underlying editor on the same file and cursor when leaving the view.
  win:on("BufWinEnter", function()
    if api.nvim_get_current_win() == win.win and api.nvim_win_is_valid(parent) and api.nvim_win_get_buf(parent) ~= win.buf then
      api.nvim_win_set_buf(parent, win.buf)
    end
  end)
  win:on("SafeState", function()
    if api.nvim_get_current_win() ~= win.win then return end
    local current = vim.fn.getwininfo(win.win)[1].textoff
    -- LazyVim can show or hide the tab bar after the file opens.
    local moved = api.nvim_win_get_position(win.win)[1] ~= row()
      or api.nvim_win_get_height(win.win) ~= height()
    if moved and win.backdrop then win.backdrop:update() end
    if moved or current ~= gutter then
      gutter = current
      win:update()
    end
  end)
  win:on("CursorMoved", function()
    if api.nvim_get_current_win() == win.win and api.nvim_win_is_valid(parent) and api.nvim_win_get_buf(parent) == win.buf then
      api.nvim_win_set_cursor(parent, api.nvim_win_get_cursor(win.win))
    end
  end)
  win:on("WinEnter", function()
    if api.nvim_win_get_config(0).relative == "" then
      vim.schedule(function()
        if win:valid() then win:close() end
      end)
    end
  end)
end

return {
  "folke/snacks.nvim",
  keys = { { "<leader>uM", toggle, desc = "Toggle centered margins" } },
  init = function()
    local group = api.nvim_create_augroup("CenterFirstEditor", { clear = true })
    local started = false
    api.nvim_create_autocmd({ "VimEnter", "BufWinEnter" }, {
      group = group,
      callback = vim.schedule_wrap(function()
        if started or vim.v.vim_did_enter == 0 or #api.nvim_list_uis() == 0 then return end
        if vim.bo.buftype ~= "" or api.nvim_win_get_config(0).relative ~= "" then return end
        started = true
        api.nvim_clear_autocmds({ group = group })
        toggle()
      end),
    })
  end,
}
