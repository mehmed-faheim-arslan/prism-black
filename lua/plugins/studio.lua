local studio = require("config.studio")
return {
  { "nvim-treesitter/nvim-treesitter", opts = { ensure_installed = { "cpp", "rust", "c", "python", "javascript", "typescript" } } },
  { "jay-babu/mason-nvim-dap.nvim", enabled = false },
  {
    "mfussenegger/nvim-dap",
    opts = function()
      local dap = require("dap")
      dap.adapters.gdb = { type = "executable", command = "gdb", args = { "-nx", "-q", "-i", "dap" } }
      for _, ft in ipairs({ "zig", "c", "cpp", "rust" }) do
        dap.configurations[ft] = { {
          name = "Launch executable", type = "gdb", request = "launch",
          program = studio.executable, cwd = studio.root,
        } }
      end
    end,
  },
  { "neovim/nvim-lspconfig", opts = { inlay_hints = { enabled = false } } },
  { "folke/todo-comments.nvim", opts = { keywords = { SAFETY = { icon = "!", color = "warning" } } } },
  {
    "nvim-mini/mini.hipatterns",
    event = "VeryLazy",
    opts = function()
      return { highlighters = {
        hex = require("mini.hipatterns").gen_highlighter.hex_color({ style = "inline" }),
        trailing = { pattern = "%s+$", group = "PrismTrailing" },
      } }
    end,
  },
  {
    "nvim-mini/mini.animate",
    event = "VeryLazy",
    opts = function()
      local a = require("mini.animate")
      local timing = a.gen_timing.linear({ duration = 70, unit = "total" })
      return {
        cursor = { timing = timing, path = a.gen_path.line({
          predicate = function(d) return math.abs(d[1]) >= 5 end,
        }) },
        scroll = { timing = timing },
        open = { enable = false }, close = { enable = false }, resize = { enable = false },
      }
    end,
  },
  {
    "folke/snacks.nvim",
    keys = {
      { "<leader>cp", function() Snacks.picker.lsp_definitions({ auto_confirm = false, layout = "default" }) end, desc = "Preview definition" },
      { "<leader>zf", function() Snacks.terminal.toggle(nil, { cwd = studio.root(), win = { position = "float", width = 0.85, height = 0.8 } }) end, desc = "Floating project terminal" },
      { "<leader>zb", function() studio.build("build") end, desc = "Build active project" },
      { "<leader>zr", function() studio.build("run") end, desc = "Run active project" },
      { "<leader>zt", function() studio.build("test") end, desc = "Test active project" },
      { "<leader>zn", function() studio.build("nearest") end, desc = "Test under cursor" },
      { "<leader>za", function() studio.inspect(false) end, desc = "Disassemble executable" },
      { "<leader>zm", studio.memory, desc = "Read paused process memory" },
      { "<leader>zh", function() studio.inspect(true) end, desc = "Hex preview of file" },
    },
  },
}
