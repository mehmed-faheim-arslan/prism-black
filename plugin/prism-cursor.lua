local api = vim.api
local group = api.nvim_create_augroup("PrismCursorDiagnostics", { clear = true })
local match
local function clear()
  if match and api.nvim_win_is_valid(match.win) then
    pcall(vim.fn.matchdelete, match.id, match.win)
  end
  match = nil
end
api.nvim_create_autocmd(
  { "CursorMoved", "InsertEnter", "WinLeave", "BufLeave", "ColorSchemePre", "DiagnosticChanged" },
  { group = group, callback = clear }
)
api.nvim_create_autocmd("CursorHold", {
  group = group,
  callback = function()
    if vim.bo.buftype ~= "" or vim.b.lsp_floating_preview then
      return
    end
    local opts = { scope = "cursor", focus = false, source = "if_many" }
    if vim.g.prism_v2_active then
      clear()
      local pos = api.nvim_win_get_cursor(0)
      local row, col = pos[1] - 1, pos[2]
      local best
      for _, d in ipairs(vim.diagnostic.get(0)) do
        if
          (row > d.lnum or row == d.lnum and col >= d.col)
          and (row < d.end_lnum or row == d.end_lnum and col < d.end_col)
          and (not best or d.severity < best.severity)
        then
          best = d
        end
      end
      if best then
        local start = row == best.lnum and best.col or 0
        local stop = row == best.end_lnum and best.end_col or #api.nvim_get_current_line()
        match = {
          win = api.nvim_get_current_win(),
          id = vim.fn.matchaddpos("PrismRange" .. best.severity, { { row + 1, start + 1, stop - start } }, 1),
        }
        opts.border = "single"
        opts.severity_sort = true
      end
      local _, win = vim.diagnostic.open_float(opts)
      if win and best then
        local hl = ({ "DiagnosticError", "DiagnosticWarn", "DiagnosticInfo", "DiagnosticHint" })[best.severity]
        vim.wo[win].winhighlight = "Normal:NormalFloat,FloatBorder:" .. hl
      end
      return
    end
    vim.diagnostic.open_float(opts)
  end,
})
