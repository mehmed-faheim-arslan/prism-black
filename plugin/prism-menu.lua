local function panel()
  local win = vim.api.nvim_get_current_win()
  local buf = vim.api.nvim_get_current_buf()
  local pos = vim.api.nvim_win_get_cursor(win)
  if #vim.lsp.get_clients({bufnr=buf,method="textDocument/hover"}) == 0 then
    return vim.notify("No language server provides documentation here")
  end
  vim.lsp.buf_request_all(buf, "textDocument/hover", function(client)
    return vim.lsp.util.make_position_params(win, client.offset_encoding)
  end, function(results)
    if vim.api.nvim_get_current_win() ~= win or vim.api.nvim_get_current_buf() ~= buf
        or not vim.deep_equal(pos,vim.api.nvim_win_get_cursor(win)) then return end
    local lines = {}
    for _, reply in pairs(results) do
      if reply.result and reply.result.contents then
        vim.list_extend(lines,vim.lsp.util.convert_input_to_markdown_lines(reply.result.contents))
      end
    end
    if #lines == 0 then return vim.notify("No documentation returned for this symbol") end
    vim.cmd("botright vnew")
    vim.bo.buftype, vim.bo.bufhidden, vim.bo.swapfile = "nofile","wipe",false
    vim.api.nvim_buf_set_lines(0,0,-1,false,lines)
    vim.bo.filetype = "markdown"
    vim.bo.modifiable = false
    vim.wo.wrap = true
    vim.wo.linebreak = true
    vim.keymap.set("n","q","<cmd>close<cr>",{buffer=true})
  end)
end
vim.keymap.set("n","<leader>dd",panel,{desc="Documentation split"})
local function add(key,fn,desc)
  vim.keymap.set("n","<leader>D"..key,fn,{desc=desc})
end
add("d",panel,"Documentation split")
add("s",function() vim.lsp.buf.signature_help() end,"Signature")
vim.keymap.set("n","<leader>Dm","<leader>m",{remap=true,desc="Manual for word"})
add("M",function() Snacks.picker.man() end,"Search manuals")
add("h",function() Snacks.picker.help() end,"Neovim help")
add("g",function() vim.lsp.buf.definition() end,"Definition")
add("r",function() vim.lsp.buf.references() end,"References")
vim.api.nvim_create_autocmd("User",{pattern="VeryLazy",once=true,callback=function()
  require("which-key").add({{"<leader>D",group="Documentation"}})
end})
