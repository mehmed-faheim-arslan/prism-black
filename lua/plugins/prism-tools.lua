-- Extend Prism Black without replacing the existing Studio or debugger keys.
local function setup()
  local function map(keys, desc, action)
    vim.keymap.set("n", "<leader>" .. keys, action, { desc = desc })
  end
  local function zigdir()
    local result = vim.system({ "zig", "env" }, { text = true }):wait(3000)
    local dir = result.stdout and result.stdout:match('%.std_dir%s*=%s*"([^"]+)"')
    if not dir or vim.fn.isdirectory(dir) ~= 1 then
      vim.notify("Cannot locate the Zig standard library. Check zig env.", vim.log.levels.WARN)
      return
    end
    return dir
  end
  map("zs", "Zig standard library source", function()
    local dir = zigdir()
    if dir then
      Snacks.picker.files({ cwd = dir, title = "Zig standard library" })
    end
  end)
  map("De", "Search Zig examples and tests", function()
    local dir = zigdir()
    if dir then
      Snacks.picker.grep({
        cwd = dir,
        title = "Zig examples, tests and usages",
        search = vim.fn.expand("<cword>"),
        regex = false,
      })
    end
  end)
  map("Dl", "Offline Zig language reference", function()
    local dir = zigdir()
    if dir then
      local file = vim.fs.dirname(vim.fs.dirname(dir)) .. "/doc/langref.html"
      if vim.fn.filereadable(file) == 1 then
        vim.ui.open(file)
      else
        vim.notify("Zig language reference missing from " .. file)
      end
    end
  end)
  local docs
  map("Dz", "Toggle local Zig API documentation", function()
    if docs then
      docs:kill(15)
      docs = nil
      vim.notify("Stopped Zig documentation server")
      return
    end
    local proc
    proc = vim.system(
      { "zig", "std", "--open-browser" },
      { text = true },
      vim.schedule_wrap(function(result)
        if docs ~= proc then
          return
        end
        docs = nil
        if result.code ~= 0 then
          vim.notify(result.stderr or "zig std failed", vim.log.levels.WARN)
        end
      end)
    )
    docs = proc
    vim.notify("Starting Zig docs in your browser. Press Space D z again to stop.")
  end)
  local group = vim.api.nvim_create_augroup("PrismTools", { clear = true })
  vim.api.nvim_create_autocmd("VimLeavePre", {
    group = group,
    callback = function()
      if docs then
        docs:kill(15)
      end
    end,
  })
  map("Dp", "Peek definition", function()
    Snacks.picker.lsp_definitions({ auto_confirm = false, layout = "default" })
  end)
  map("Di", "Toggle inlay hints", function()
    local opts = { bufnr = 0 }
    vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled(opts), opts)
  end)
  map("Dt", "Inspect inferred type via hover", function()
    vim.lsp.buf.hover()
  end)
  map("Dc", "Call hierarchy", function()
    if #vim.lsp.get_clients({ bufnr = 0, method = "textDocument/prepareCallHierarchy" }) == 0 then
      vim.notify("No call hierarchy support here. Use Space D r for references.")
      return
    end
    vim.ui.select({ "Incoming calls", "Outgoing calls" }, { prompt = "Call hierarchy" }, function(_, i)
      if i == 1 then
        Snacks.picker.lsp_incoming_calls()
      elseif i == 2 then
        Snacks.picker.lsp_outgoing_calls()
      end
    end)
  end)
  map("zd", "Start or continue debugger", function()
    require("dap").continue()
  end)
  map("ze", "Open build quickfix list", function()
    if vim.fn.getqflist({ size = 0 }).size == 0 then
      return vim.notify("Quickfix list is empty")
    end
    vim.cmd.copen()
  end)
  map("zF", "Format current Zig buffer", function()
    if vim.bo.filetype ~= "zig" then
      return vim.notify("Use Space c f outside Zig")
    end
    vim.lsp.buf.format({ name = "zls", async = false, timeout_ms = 3000 })
  end)

  -- Keep the latest 200 distinct diagnostic arrivals in memory for this session.
  local history, previous = {}, {}
  vim.api.nvim_create_autocmd("DiagnosticChanged", {
    group = group,
    callback = function(ev)
      local file = vim.api.nvim_buf_get_name(ev.buf)
      if file == "" or vim.bo[ev.buf].buftype ~= "" then
        return
      end
      local seen = {}
      for _, d in ipairs(vim.diagnostic.get(ev.buf)) do
        local id = table.concat({ d.lnum, d.col, d.severity, d.source or "", d.message }, "\0")
        if not seen[id] and not (previous[ev.buf] or {})[id] then
          table.insert(
            history,
            1,
            {
              file = file,
              pos = { d.lnum + 1, d.col },
              text = os.date("%H:%M:%S ") .. vim.diagnostic.severity[d.severity] .. " " .. vim.fn.fnamemodify(
                file,
                ":t"
              ) .. ":" .. (d.lnum + 1) .. " " .. d.message:gsub("%s+", " "),
            }
          )
          if #history > 200 then
            table.remove(history)
          end
        end
        seen[id] = true
      end
      previous[ev.buf] = seen
    end,
  })
  vim.api.nvim_create_autocmd("BufWipeout", {
    group = group,
    callback = function(ev)
      previous[ev.buf] = nil
    end,
  })
  map("Dx", "Diagnostic history", function()
    if #history == 0 then
      return vim.notify("No diagnostics recorded this session")
    end
    Snacks.picker.pick({
      title = "Diagnostic history",
      items = vim.deepcopy(history),
      format = "text",
      preview = "file",
      confirm = "jump",
    })
  end)
end

return {
  { "folke/snacks.nvim", init = setup },
  {
    "folke/noice.nvim",
    opts = { lsp = { signature = { enabled = true, auto_open = { enabled = true, trigger = true } } } },
  },
}
