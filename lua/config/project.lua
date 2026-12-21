local M = {}
local native = { "Makefile", "CMakeLists.txt" }
local markers = {
  c = native,
  cpp = native,
  zig = { "build.zig" },
  rust = { "Cargo.toml" },
  python = { "pyproject.toml", "pytest.ini", "setup.py", "requirements.txt", ".venv" },
  javascript = { "package.json" },
  typescript = { "package.json" },
  go = { "go.mod" },
  lua = { ".luarc.json" },
}
local function exists(path)
  return vim.uv.fs_stat(path) ~= nil
end

function M.current()
  local file = vim.api.nvim_buf_get_name(0)
  local ft = ({ javascriptreact = "javascript", typescriptreact = "typescript" })[vim.bo.filetype]
    or vim.bo.filetype
  local dir = file ~= "" and vim.fs.dirname(file) or vim.fn.getcwd()
  local root = vim.fs.root(dir, { vim.list_extend({ ".git" }, markers[ft] or {}) }) or dir
  local play = vim.fs.root(dir, "play")
  if play and exists(play .. "/mise-tasks/build") and vim.startswith(file, play .. "/src/") then
    root = play
  end
  local lang, name = file:sub(#root + 2):match("^src/([^/]+)/([%w_][%w_-]*)/")
  if lang ~= ft then
    name = nil
  end
  local bin = ({ zig = "zig-out/bin", rust = "target/debug" })[ft] or "bin"
  if name and ft == "rust" then
    bin = "src/rust/" .. name .. "/target/debug"
  end
  return {
    ft = ft,
    file = file,
    root = root,
    name = name,
    play = root == play and name ~= nil,
    bin = root .. "/" .. bin .. "/",
    cache = vim.fn.stdpath("cache") .. "/prism/" .. vim.fn.sha256(file),
  }
end

local function script(root, names)
  local ok, pkg = pcall(function()
    return vim.json.decode(table.concat(vim.fn.readfile(root .. "/package.json"), "\n"))
  end)
  if not ok or type(pkg) ~= "table" or type(pkg.scripts) ~= "table" then
    return
  end
  for _, name in ipairs(names) do
    if pkg.scripts[name] then
      local manager = exists(root .. "/pnpm-lock.yaml") and "pnpm"
        or exists(root .. "/yarn.lock") and "yarn"
        or "npm"
      return { manager, "run", name }
    end
  end
end

local function rust(tool)
  local path = vim.fn.expand("~/.cargo/bin/") .. tool
  return vim.fn.executable(path) == 1 and path or tool
end

local function test_name()
  local n = vim.treesitter.get_node()
  while n do
    if n:type() == "test_declaration" then
      local id = n:named_child(0)
      if id and id:type() == "string" then
        return vim.treesitter.get_node_text(id, 0):sub(2, -2)
      end
    elseif n:type() == "function_item" or n:type() == "function_definition" then
      local id = n:field("name")[1]
      if id then
        return vim.treesitter.get_node_text(id, 0)
      end
    end
    n = n:parent()
  end
end

-- Each step is an argument vector. Never expand filenames through a shell.
function M.plan(p, action)
  local ft, root, file = p.ft, p.root, p.file
  local build, run, nearest = action == "build", action == "run", action == "nearest"
  local function has(path)
    return exists(root .. "/" .. path)
  end
  local function one(...)
    return { { ... } }
  end
  local function compiled(args)
    vim.fn.mkdir(vim.fs.dirname(p.cache), "p")
    return run and { args, { p.cache } } or { args }
  end
  if p.play and not nearest then
    return one("./play", action, p.name)
  end
  if ft == "zig" then
    if nearest then
      local name = test_name()
      if name and name ~= "" then
        return one("zig", "test", file, "--test-filter", name)
      end
      return nil, "Place the cursor in a named Zig test"
    end
    if not has("build.zig") then
      if build then
        return compiled({ "zig", "build-exe", file, "-femit-bin=" .. p.cache })
      end
      return one("zig", action, file)
    end
    local cmd = { "zig", "build" }
    if not build then
      table.insert(cmd, action)
    end
    if p.name and has("constraints.sh") then
      table.insert(cmd, "-Dtry=" .. p.name)
    end
    return { cmd }
  elseif ft == "c" or ft == "cpp" then
    if nearest then
      return nil, "Use Space z t for the project's C/C++ test target"
    end
    if p.name and has("constraints.sh") and has("Makefile") then
      if build then
        return one("make", "bin/" .. p.name)
      end
      return one("make", action, "PROJECT=" .. p.name)
    end
    if has("Makefile") then
      if build then
        return one("make")
      end
      if run and not table.concat(vim.fn.readfile(root .. "/Makefile"), "\n"):match("%f[%w]run%s*:") then
        local exe = M.executable(p)
        if not exe then
          return nil, "Run cancelled"
        end
        return { { "make" }, { exe } }
      end
      return one("make", action)
    end
    if has("CMakeLists.txt") then
      local steps = { { "cmake", "-S", ".", "-B", "build" }, { "cmake", "--build", "build" } }
      if run then
        local exe = M.executable(p)
        if not exe then
          return nil, "Run cancelled"
        end
        table.insert(steps, { exe })
      elseif not build then
        table.insert(steps, { "ctest", "--test-dir", "build", "--output-on-failure" })
      end
      return steps
    end
    if not (run or build) then
      return nil, "No test target found"
    end
    if file:match("%.h%w*$") then
      return nil, "Select a source file to compile"
    end
    return compiled({ ft == "c" and "cc" or "c++", "-g", file, "-o", p.cache })
  elseif ft == "rust" then
    local manifest = p.play and ("src/rust/" .. p.name .. "/Cargo.toml") or "Cargo.toml"
    local name = nearest and test_name()
    if nearest and not name then
      return nil, "Place the cursor inside a Rust test"
    end
    if has(manifest) then
      return one(rust("cargo"), nearest and "test" or action, "--manifest-path", manifest, name)
    end
    local cmd = { rust("rustc"), "-g", file, "-o", p.cache }
    if build or run then
      return compiled(cmd)
    end
    table.insert(cmd, "--test")
    return { compiled(cmd)[1], { p.cache, name } }
  elseif ft == "python" then
    local py = has(".venv/bin/python") and root .. "/.venv/bin/python" or "python3"
    if build then
      return one(py, "-m", "py_compile", file)
    end
    if run then
      return one(py, file)
    end
    local name = nearest and test_name()
    if nearest and (not name or not name:match("^test")) then
      return nil, "Place the cursor inside a Python test"
    end
    local pytest = has("pytest.ini") or has(".venv/bin/pytest") or vim.fn.executable("pytest") == 1
    if pytest then
      return one(py, "-m", "pytest", nearest and file or nil, nearest and "-k" or nil, name)
    end
    if nearest then
      return one(py, "-m", "unittest", "-k", name, file)
    end
    return one(py, "-m", "unittest", "discover")
  elseif ft == "javascript" or ft == "typescript" then
    if nearest then
      return nil, "Use Space z t for the JavaScript or TypeScript test suite"
    end
    local cmd = has("package.json") and script(root, run and { "start", "dev" } or { action })
    if cmd then
      return { cmd }
    end
    if build and ft == "typescript" then
      local tsc = has("node_modules/.bin/tsc") and root .. "/node_modules/.bin/tsc" or "tsc"
      return one(tsc, "--noEmit", not has("tsconfig.json") and file or nil)
    end
    if run and has("package.json") then
      return nil, "No start or dev script in package.json"
    end
    if run then
      return one("node", file)
    end
    if build then
      return one("node", "--check", file)
    end
    return one("node", "--test")
  elseif ft == "go" and not nearest then
    return one("go", action, has("go.mod") and (run and "." or "./...") or file)
  elseif ft == "lua" and (build or run) then
    if build then
      return one("luac", "-p", file)
    end
    return one("lua", file)
  end
  return nil, "No " .. action .. " action for " .. ft .. ". Use Space z f for a terminal."
end

function M.executable(p)
  local path = p.bin
  if exists(p.root .. "/CMakeLists.txt") and not exists(p.root .. "/Makefile") then
    path = p.root .. "/build/"
  end
  local candidates = vim.tbl_filter(function(f)
    return vim.fn.executable(f) == 1 and vim.fn.isdirectory(f) == 0
  end, vim.fn.globpath(path, "*", false, true))
  if p.name then
    path = path .. p.name
  elseif #candidates == 1 then
    path = candidates[1]
  elseif exists(p.cache) then
    path = p.cache
  end
  local value = vim.fn.input("Executable: ", path, "file")
  if value ~= "" then
    return vim.fs.abspath(value)
  end
end
return M
