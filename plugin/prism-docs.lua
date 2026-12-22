local map = vim.keymap.set
map("n", "<leader>k", function() vim.lsp.buf.hover() end, { desc = "Symbol documentation" })
map("n", "<leader>ck", function() vim.lsp.buf.signature_help() end, { desc = "Function signature" })
map("n", "<leader>m", function()
  local word = vim.fn.expand("<cword>")
  if word == "" then return Snacks.picker.man() end
  vim.cmd.Man({ args = { word } })
end, { desc = "Man page for word" })
