-- ZLS can return only Text, even for assignments. Preserve any more specific
-- kinds it supplies and classify direct writes using the parsed Zig source.
local function zig_references(err, refs, ctx, config)
  local client = vim.lsp.get_client_by_id(ctx.client_id)
  local buf = ctx.bufnr
  if refs and client and vim.api.nvim_buf_is_loaded(buf) and vim.treesitter.highlighter.active[buf] then
    local kind = vim.lsp.protocol.DocumentHighlightKind
    for _, ref in ipairs(refs) do
      if not ref.kind or ref.kind == kind.Text then
        local pos = ref.range.start
        local line = vim.api.nvim_buf_get_lines(buf, pos.line, pos.line + 1, false)[1]
        if line then
          local col = vim.str_byteindex(line, client.offset_encoding, pos.character, false)
          local node = vim.treesitter.get_node({ bufnr = buf, pos = { pos.line, col } })
          if node and node:type() == "identifier" then
            local parent = node:parent()
            local write = parent and (parent:type() == "variable_declaration"
              or parent:type() == "assignment_expression") and parent:named_child(0) == node
            ref.kind = write and kind.Write or kind.Read
          end
        end
      end
    end
  end
  return vim.lsp.handlers["textDocument/documentHighlight"](err, refs, ctx, config)
end

return {
  {
    "HiPhish/rainbow-delimiters.nvim",
    lazy = false,
    init = function()
      vim.g.rainbow_delimiters = {
        highlight = {
          "PrismBracket1", "PrismBracket2", "PrismBracket3",
          "PrismBracket4", "PrismBracket5", "PrismBracket6",
        },
      }
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter-context",
    event = "VeryLazy",
    opts = {
      max_lines = 3,
      min_window_height = 12,
      trim_scope = "inner",
      zindex = 35, -- above the centered editor, below popups
    },
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = { zls = { mason = false, handlers = { ["textDocument/documentHighlight"] = zig_references } } },
      diagnostics = { virtual_text = false, virtual_lines = false, underline = true },
    },
  },
  {
    "folke/snacks.nvim",
    opts = {
      indent = {
        indent = { hl = { "SnacksIndent1", "SnacksIndent2", "SnacksIndent3", "SnacksIndent4" } },
        scope = { enabled = true, only_current = true },
      },
      dashboard = {
        width = 46,
        preset = {
          header = [[
██████╗ ██████╗ ██╗███████╗███╗   ███╗
██╔══██╗██╔══██╗██║██╔════╝████╗ ████║
██████╔╝██████╔╝██║███████╗██╔████╔██║
██╔═══╝ ██╔══██╗██║╚════██║██║╚██╔╝██║
██║     ██║  ██║██║███████║██║ ╚═╝ ██║
╚═╝     ╚═╝  ╚═╝╚═╝╚══════╝╚═╝     ╚═╝
───  B L A C K  ───]],
        },
        sections = {
          { section = "header" },
          { section = "keys", gap = vim.o.lines >= 38 and 1 or 0, padding = 2 },
          { section = "projects", limit = 3, padding = 1, enabled = vim.o.lines >= 29 },
          function()
            local ms = require("lazy").stats().startuptime
            return { text = string.format("Startup  %.0f ms", ms), align = "center", hl = "footer" }
          end,
        },
      },
    },
  },
  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      local theme = {}
      for mode, color in pairs({
        normal = "#2bd8ff", insert = "#3ef0a6", visual = "#c088ff",
        replace = "#ff6969", command = "#ffce4e", inactive = "#899bad",
      }) do
        theme[mode] = {
          a = { fg = "#000000", bg = color, gui = "bold" },
          b = { fg = "#f2f4f8", bg = "#000000" },
          c = { fg = "#899bad", bg = "#000000" },
        }
      end
      opts.options.theme = theme
      opts.options.section_separators = ""
      opts.options.component_separators = ""
      opts.sections = {
        lualine_a = { "mode" },
        lualine_b = { { "filename", path = 0 } },
        lualine_c = { require("config.studio").breadcrumb, "diagnostics" },
        lualine_x = { "selectioncount", "branch" },
        lualine_y = { "filetype" },
        lualine_z = { "location" },
      }
    end,
  },
}
