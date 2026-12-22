vim.api.nvim_create_autocmd("CursorHold", {
  group = vim.api.nvim_create_augroup("PrismCursorDiagnostics", { clear = true }),
  callback = function()
    if vim.bo.buftype ~= "" or vim.b.lsp_floating_preview then return end
    vim.diagnostic.open_float({ scope = "cursor", focus = false, source = "if_many" })
  end,
})
