for _, lang in ipairs({ "zig", "c", "cpp", "rust", "python", "javascript", "typescript", "tsx", "lua" }) do
  local code = "app.window().title(format(read(x)))"
  if lang == "zig" then
    code = "fn main() void { " .. code .. "; }"
  elseif lang == "rust" then
    code = "fn main() { " .. code .. "; }"
  elseif lang == "c" or lang == "cpp" then
    code = "void main(){ " .. code .. "; }"
  end
  local root = vim.treesitter.get_string_parser(code, lang):parse()[1]:root()
  local q = vim.treesitter.query.get(lang, "highlights")
  local count = 0
  for id, node in q:iter_captures(root, code, 0, -1) do
    if q.captures[id]:match("^prism.level") then
      count = count + 1
      assert(q.captures[id] == "prism.level" .. count, lang .. q.captures[id])
    end
  end
  assert(count == 4, lang .. " count " .. count)
  print(lang, count)
end
