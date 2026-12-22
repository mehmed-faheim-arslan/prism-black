-- The receiver of a method call is a sibling of the member name.
-- Count each step on that path, without counting the method's () twice.
local members = {
  field_expression = true, member_expression = true, attribute = true,
  dot_index_expression = true, method_index_expression = true,
}
local function steps(node)
  local n = 0
  while node do
    local kind = node:type()
    if members[kind] then
      n = n + 1
      node = node:named_child(0)
    elseif kind == "call_expression" or kind == "call" or kind == "function_call" then
      node = node:field(kind == "function_call" and "name" or "function")[1]
      if node and not members[node:type()] then n = n + 1 end
    elseif kind == "parenthesized_expression" or kind == "index_expression"
        or kind == "subscript_expression" or kind == "subscript" or kind == "dereference_expression" or kind == "null_coercion_expression" then
      node = node:named_child(0)
    else
      if kind == "builtin_function" then n = n + 1 end
      break
    end
  end
  return n
end

vim.treesitter.query.add_predicate("prism-level?", function(match, _, _, pred)
  if not vim.g.prism_v2_active and vim.g.colors_name ~= "prism" and vim.g.colors_name ~= "prism-black" then return false end
  local node = match[pred[2]][1]:parent()
  local level = steps(node)
  while node and node:type() ~= "block" do
    if node:type() == "arguments" or node:type() == "argument_list" then
      level = level + steps(node:parent())
    end
    node = node:parent()
  end
  return (level - 1) % 6 + 1 == tonumber(pred[3])
end, { force = true })
vim.treesitter.query.add_predicate("prism-v2?", function() return vim.g.prism_v2_active == true end, { force = true })
