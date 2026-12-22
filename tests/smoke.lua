local function check()
  assert(vim.g.colors_name == "prism-black-v2")
  assert(vim.api.nvim_get_hl(0, { name = "Normal" }).bg == 0)
  for _, key in ipairs({ "zb", "zr", "zt", "zn", "uM" }) do
    assert(vim.fn.maparg(" " .. key, "n") ~= "", "Missing mapping: " .. key)
  end
  dofile("tests/chain.lua")
end
local ok, err = pcall(check)
if not ok then
  print(err)
  vim.cmd("cquit 1")
end
print("Prism Black checks passed")
vim.cmd("qa!")
