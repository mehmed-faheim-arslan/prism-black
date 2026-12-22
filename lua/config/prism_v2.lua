return function(name)
  local api = vim.api
  vim.cmd.runtime("colors/prism-black.lua")
  vim.g.colors_name = name
  vim.g.prism_v2_active = true
  local bg = ({ ["prism-graphite"] = "#101114", ["prism-midnight"] = "#080d16" })[name] or "#000000"
  local panel = ({ ["prism-graphite"] = "#1a1c21", ["prism-midnight"] = "#111d30" })[name] or "#0b1018"
  local function set(groups, fg, back, bold, italic)
    for group in groups:gmatch("%S+") do
      api.nvim_set_hl(0, group, { fg = fg, bg = back, bold = bold, italic = italic })
    end
  end
  local text, muted, ice, gold = "#e2e6ed", "#758b87", "#b5ccdf", "#f2c66d"
  local colors = { "#62d9ff", "#ffd580", "#c4a7ff", "#65e6bf", "#ff8fa3", "#91aeff" }
  for i, c in ipairs(colors) do
    set("@prism.level" .. i .. " PrismBracket" .. i, c)
  end
  set(
    "Normal SignColumn FoldColumn EndOfBuffer NeoTreeNormal NeoTreeNormalNC SnacksNormal SnacksNormalNC SnacksDashboardNormal StatusLine TabLine",
    text,
    bg
  )
  set("NormalNC", "#b2bdcc", bg == "#000000" and "#05080d" or bg)
  set("CursorLine CursorColumn", nil, bg == "#000000" and "#080c12" or panel)
  set("LineNr LineNrAbove LineNrBelow", muted, bg)
  set("CursorLineNr", gold, bg, true)
  set(
    "NormalFloat SnacksPickerNormal SnacksPickerList SnacksPickerInput SnacksPickerPreview WhichKeyNormal LazyNormal MasonNormal BlinkCmpDoc BlinkCmpSignatureHelp",
    text,
    panel
  )
  set("Pmenu BlinkCmpMenu", text, bg == "#000000" and "#0d131c" or panel)
  set(
    "FloatBorder BlinkCmpMenuBorder BlinkCmpDocBorder BlinkCmpSignatureHelpBorder SnacksPickerBorder WhichKeyBorder",
    "#304153",
    panel
  )
  set("PmenuSel BlinkCmpMenuSelection Visual SnacksPickerListCursorLine", text, "#192d40")
  set("TreesitterContext TreesitterContextBottom", text, "#101923")
  set(
    "BufferLineFill BufferLineBackground BufferLineSeparator BufferLineSeparatorSelected StatusLineNC TabLineFill",
    muted,
    bg
  )
  set("BufferLineBufferSelected BufferLineIndicatorSelected", ice, bg, true)
  set("SnacksIndentScope", "#50788e")
  for i, c in ipairs({ "#1b242c", "#242f38", "#202f32", "#2c2937" }) do
    set("SnacksIndent" .. i, c)
  end
  set("GitSignsAdd", "#779e78")
  set("GitSignsChange", "#658fa8")
  set("GitSignsDelete", "#b8727b")
  set("Comment @comment @lsp.type.comment", muted)
  set("@comment.documentation", muted, nil, false, true)
  set("Identifier @variable @lsp.type.variable @lsp.typemod.variable.mutable", text)
  set(
    "Keyword Statement Conditional Repeat Exception @keyword @keyword.function @keyword.return @keyword.conditional @keyword.repeat @keyword.modifier @keyword.exception @keyword.operator @keyword.type @keyword.coroutine @keyword.conditional.ternary @lsp.type.keyword @prism.assignment",
    "#ff9166"
  )
  set("Function @function.call @function.method.call @lsp.type.function @lsp.type.method", "#66d9ef")
  set(
    "@function @function.method @lsp.typemod.function.declaration @lsp.typemod.method.declaration",
    "#66d9ef",
    nil,
    true
  )
  set("Type Structure Typedef @type @type.builtin @lsp.type.type @lsp.type.struct @lsp.type.class", "#94abff")
  set("@type.definition @lsp.typemod.struct.declaration @lsp.typemod.class.declaration", "#94abff", nil, true)
  set("String Character @string @character @lsp.type.string", "#a8d978")
  set(
    "Number Constant Float Boolean @boolean @number @number.float @constant @constant.builtin @lsp.type.number @lsp.type.enumMember @lsp.typemod.variable.readonly @prism.comparison",
    gold
  )
  set("@variable.parameter @lsp.type.parameter", ice, nil, false, true)
  set("Operator @operator @lsp.type.operator @prism.math", ice)
  set("@prism.pointer", colors[4])
  set("@prism.logical @function.builtin.zig @prism.compile", colors[3])
  set("@keyword.import @prism.import", "#829eba")
  set("@prism.error", "#ff887d")
  set("@prism.allocator", "#ccb7ff")
  set("DiagnosticUnnecessary", muted)
  api.nvim_set_hl(0, "DiagnosticDeprecated", { fg = muted, strikethrough = true })
  set("LspSignatureActiveParameter BlinkCmpSignatureHelpActiveParameter", gold, "#192d40", true)
  set("MatchParen", text, "#294f64", true)
  set("@markup.heading Title FloatTitle", colors[1], nil, true)
  for i, kind in ipairs({ "Error", "Warn", "Info", "Hint" }) do
    local c = ({ "#ff606b", "#efbf68", "#64bcff", "#80b8a6" })[i]
    set("Diagnostic" .. kind .. " DiagnosticSign" .. kind, c)
    api.nvim_set_hl(0, "DiagnosticUnderline" .. kind, { undercurl = true, sp = c })
    set("PrismRange" .. i, nil, ({ "#32171e", "#302714", "#112737", "#132c25" })[i])
  end
  local group = api.nvim_create_augroup("PrismV2Reset", { clear = true })
  api.nvim_create_autocmd("ColorSchemePre", {
    group = group,
    once = true,
    callback = function()
      vim.g.prism_v2_active = nil
    end,
  })
end
