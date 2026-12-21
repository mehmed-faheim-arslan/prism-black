local M = {}

local project = require("config.project")

function M.root()
  return project.current().root
end

function M.executable()
  return project.executable(project.current()) or require("dap").ABORT
end

local function ancestor()
  if not vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()] then
    return
  end
  local node = vim.treesitter.get_node()
  while
    node
    and not vim.tbl_contains(
      {
        "function_declaration",
        "function_definition",
        "function_item",
        "method_definition",
        "method_declaration",
        "arrow_function",
      },
      node:type()
    )
  do
    node = node:parent()
  end
  return node
end

function M.breadcrumb()
  if vim.bo.buftype ~= "" or vim.o.columns < 80 then
    return ""
  end
  local node = ancestor()
  local names = {}
  while node do
    if
      node:type() == "function_declaration"
      or node:type() == "function_definition"
      or node:type() == "function_item"
      or node:type() == "method_definition"
      or node:type() == "method_declaration"
      or node:type() == "variable_declarator"
      or node:type() == "variable_declaration"
      or node:type() == "class_definition"
    then
      local id = node:field("name")[1] or node:field("declarator")[1] or node:named_child(0)
      if id and id:type() == "function_declarator" then
        id = id:named_child(0)
      end
      if id and id:type() == "identifier" then
        table.insert(names, 1, vim.treesitter.get_node_text(id, 0))
      end
    end
    node = node:parent()
  end
  return table.concat(names, " › ")
end

local function preview(title, lines, ft)
  Snacks.win({
    title = " " .. title .. " ",
    text = lines,
    ft = ft,
    border = "single",
    width = 0.85,
    height = 0.8,
    wo = { wrap = false },
    bo = { modifiable = false },
  })
end

function M.inspect(hex)
  local path = hex and vim.fn.expand("%:p") or M.executable()
  if type(path) ~= "string" or vim.fn.filereadable(path) ~= 1 then
    return
  end
  local cmd = hex and { "hexdump", "-C", "-n", "65536", path } or { "objdump", "-d", "-C", path }
  if not hex then
    local symbol = vim.fn.input("Symbol: ", vim.bo.filetype == "zig" and "main.main" or "main")
    if symbol == "" then
      return
    end
    cmd[2] = "--disassemble=" .. symbol
  end
  vim.system(
    cmd,
    { text = true },
    vim.schedule_wrap(function(result)
      local lines = vim.split(result.code == 0 and result.stdout or result.stderr, "\n")
      if not hex and result.code == 0 and not result.stdout:find("<.->:") then
        return vim.notify("Symbol not found. Check the module prefix and debug symbols.", vim.log.levels.WARN)
      end
      preview(hex and "Disk bytes · first 64 KiB" or "Assembly", lines, hex and "xxd" or "asm")
    end)
  )
end

function M.memory()
  local session = require("dap").session()
  if not session or not session.stopped_thread_id then
    return vim.notify("Pause the debugger first")
  end
  local address = vim.fn.input("Memory address (hex): ")
  if not address:match("^0[xX]%x+$") then
    return vim.notify("Expected an address such as 0x1234")
  end
  session:request("readMemory", { memoryReference = address, count = 128 }, function(err, response)
    if err or not response.data then
      return vim.notify("Cannot read memory here", vim.log.levels.WARN)
    end
    local bytes = vim.base64.decode(response.data)
    local rows = {}
    for i = 1, #bytes, 16 do
      local part = bytes:sub(i, i + 15)
      local hex = part:gsub(".", function(c)
        return ("%02x "):format(c:byte())
      end)
      rows[#rows + 1] = ("+%04x  %-48s  %s"):format(i - 1, hex, (part:gsub("[^ -~]", ".")))
    end
    preview("Memory at " .. address, rows, "xxd")
  end)
end

local running
function M.build(action)
  if running then
    return vim.notify("A build or test is already running", vim.log.levels.WARN)
  end
  if vim.bo.buftype ~= "" or vim.fn.expand("%:p") == "" or vim.bo.modified then
    return vim.notify("Open a saved source file first", vim.log.levels.WARN)
  end
  local p = project.current()
  local steps, err = project.plan(p, action)
  if not steps then
    return vim.notify(err, vim.log.levels.WARN)
  end
  local root = p.root
  local function execute(index)
    local cmd = steps[index]
    local title = table.concat(cmd, " ")
    if vim.fn.executable(cmd[1]:sub(1, 2) == "./" and root .. "/" .. cmd[1] or cmd[1]) == 0 then
      return vim.notify("Cannot execute " .. cmd[1], vim.log.levels.ERROR)
    end
    if action == "run" and index == #steps then
      return Snacks.terminal.open(
        cmd,
        { cwd = root, auto_close = false, win = { position = "float", width = 0.85, height = 0.8 } }
      )
    end
    vim.notify(title)
    running = vim.system(
      cmd,
      { cwd = root, text = true },
      vim.schedule_wrap(function(result)
        running = nil
        if result.code == 0 and steps[index + 1] then
          return execute(index + 1)
        end
        local output = vim.trim((result.stdout or "") .. "\n" .. (result.stderr or ""))
        if result.code == 0 then
          if output == "" then
            return vim.notify(title .. " passed")
          end
          return preview(title, vim.split(output, "\n"), "text")
        end
        local items = {}
        for line in output:gmatch("[^\n]+") do
          local file, row, col, severity, msg = line:match("^%s*(.-):(%d+):(%d+): (%a+): (.*)")
          if not file then
            file, row, col, msg = line:match("^%s*(.-):(%d+):(%d+):%s+(.+)")
            severity = "error"
          end
          if file then
            table.insert(
              items,
              {
                filename = file:sub(1, 1) == "/" and file or root .. "/" .. file,
                lnum = tonumber(row),
                col = tonumber(col),
                text = msg,
                type = severity == "error" and "E" or "I",
              }
            )
          end
        end
        if #items == 0 then
          return preview(title .. " failed", vim.split(output, "\n"), "text")
        end
        vim.fn.setqflist({}, " ", { title = title, items = items })
        vim.cmd.cfirst()
        vim.notify(items[1].text, vim.log.levels.ERROR)
      end)
    )
  end
  execute(1)
end

function M.setup()
  vim.opt.foldtext = [[getline(v:foldstart) .. '  ⋯  ' .. (v:foldend - v:foldstart + 1) .. ' lines']]
  vim.api.nvim_create_autocmd("VimEnter", {
    once = true,
    nested = true,
    callback = function()
      if
        vim.fn.expand("%:p") ~= ""
        or vim.fn.argc() ~= 0
        or #vim.api.nvim_list_uis() == 0
        or vim.bo.modified
      then
        return
      end
      if
        not vim.fs.root(
          vim.fn.getcwd(),
          {
            "build.zig",
            ".git",
            "Makefile",
            "CMakeLists.txt",
            "pyproject.toml",
            "package.json",
            "Cargo.toml",
            "go.mod",
          }
        )
      then
        return
      end
      local p = require("persistence")
      if vim.fn.filereadable(p.current()) == 1 then
        p.load()
      end
    end,
  })
end
return M
