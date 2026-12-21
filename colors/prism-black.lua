-- Keep Carbonfox's plugin integrations, then apply Prism's own palette.
require("nightfox.config").set_fox("carbonfox")
require("nightfox").load()
vim.g.colors_name = "prism-black"

local black, text, muted = "#000000", "#f2f4f8", "#899bad"
local copper, ice, blue, cyan = "#ff8529", "#b6e5ff", "#2bd8ff", "#7fa6ff"
local green, gold, orange, red = "#9cee54", "#ffce4e", "#ffce4e", "#ff4949"
local function paint(groups, fg, bg, bold, italic)
  for group in groups:gmatch("%S+") do
    vim.api.nvim_set_hl(0, group, { fg = fg, bg = bg, bold = bold, italic = italic })
  end
end

-- Text, gutters and navigation
paint("Normal NormalFloat SignColumn FoldColumn EndOfBuffer NeoTreeNormal NeoTreeNormalNC SnacksNormal SnacksNormalNC", text, black)
paint("LineNr LineNrAbove LineNrBelow", "#8294a7", black)
paint("CursorLineNr", gold, black, true)
paint("CursorLine CursorColumn", nil, "#0a1017")
paint("WinSeparator FloatBorder SnacksWinSeparator", "#43586e", black)
paint("NonText Whitespace", "#425168")
paint("Visual VisualNOS", nil, "#233b50")
paint("Pmenu StatusLine TabLine", text, "#000000")
paint("StatusLineNC TabLineFill", muted, black)
paint("PmenuSel TabLineSel WildMenu", black, blue, true)
paint("Search", black, "#ffe596")
paint("CurSearch IncSearch", black, copper, true)
paint("MatchParen", "#ffffff", "#294f64", true)

-- Syntax, Tree-sitter and language server tokens
paint("Comment @comment @comment.documentation @lsp.type.comment", "#91A399")
paint("Identifier @variable @lsp.type.variable", text)
paint("Statement Keyword Conditional Repeat Exception @keyword @keyword.function @keyword.return @keyword.conditional @keyword.repeat @keyword.modifier @keyword.exception @keyword.operator @keyword.type @keyword.coroutine @keyword.conditional.ternary @lsp.type.keyword", copper, nil, true)
paint("PreProc Include Macro @keyword.import @keyword.directive @function.macro @lsp.type.macro", ice)
paint("Function @function @function.call @function.method @function.method.call @lsp.type.function @lsp.type.method", blue, nil, true)
paint("@function.builtin @variable.builtin @lsp.type.builtin", ice, nil, true)
paint("Type Structure Typedef @type @type.builtin @type.definition @lsp.type.type @lsp.type.struct @lsp.type.enum @lsp.type.class", cyan, nil, true)
paint("String Character @string @character @lsp.type.string", green)
paint("Constant Number Float @number @number.float @constant @lsp.type.number @lsp.type.enumMember", orange)
paint("Boolean @boolean @constant.builtin SpecialChar @string.escape", orange, nil, true)
paint("@variable.parameter @lsp.type.parameter", "#d4e6f8")
paint("@module @lsp.type.namespace @variable.member @property @lsp.type.property", "#b8d0e1")
paint("Operator @operator @lsp.type.operator", "#e4edf7", nil, true)
paint("Delimiter @punctuation @punctuation.bracket @punctuation.delimiter", "#a7b5c4")
paint("Todo @comment.todo", black, gold, true)
for kind, color in pairs({ Error = red, Warn = gold, Info = blue, Hint = cyan, Ok = green }) do
  paint("Diagnostic" .. kind .. " DiagnosticSign" .. kind .. " DiagnosticVirtualText" .. kind, color)
  vim.api.nvim_set_hl(0, "DiagnosticUnderline" .. kind, { undercurl = true, sp = color })
end

-- Keep editing cues legible without tinting the rest of the file.
paint("GitSignsAdd Added DiffAdded", green)
paint("GitSignsChange Changed", blue)
paint("GitSignsDelete Removed DiffRemoved ErrorMsg", red)
paint("DiffAdd", nil, "#09291c")
paint("DiffChange", nil, "#102434")
paint("DiffText", nil, "#203e58", true)
paint("DiffDelete", red, "#300e13")
paint("LspReferenceText LspReferenceRead", nil, "#163952")
paint("LspReferenceWrite", nil, "#593817", true)
paint("LspInlayHint", muted, "#0a1017")
paint("DiagnosticUnnecessary", muted)
paint("PmenuMatch SnacksPickerMatch TelescopeMatching", gold, nil, true)
paint("PmenuMatchSel", black, blue, true)
paint("NeoTreeCursorLine SnacksPickerListCursorLine TelescopeSelection", nil, "#192e40")
paint("Directory NeoTreeDirectoryName Title", blue, nil, true)
paint("Folded", ice, "#0a1017")

-- Chain levels repeat only after six distinct accents.
for i, color in ipairs({blue, gold, "#c088ff", "#3ef0a6", "#ff7692", "#81b1ff"}) do
  paint("@prism.level" .. i, color, nil, true)
end

-- Navigation: cyan headings, gold actions, violet icons, mint feedback.
local violet, mint = "#c088ff", "#3ef0a6"
paint("SnacksDashboardNormal SnacksPickerNormal SnacksPickerList SnacksPickerInput SnacksPickerPreview WhichKeyNormal LazyNormal MasonNormal", text, black)
paint("SnacksDashboardHeader SnacksDashboardTitle SnacksPickerTitle SnacksPickerInputTitle SnacksPickerPreviewTitle FloatTitle WhichKeyTitle", blue, nil, true)
paint("SnacksDashboardKey SnacksPickerPrompt WhichKey LazyButtonActiveKey", gold, nil, true)
paint("WhichKeyGroup SnacksPickerTree", violet, nil, true)
paint("SnacksDashboardDesc SnacksDashboardFile SnacksPickerFile WhichKeyDesc", text)
paint("SnacksPickerSelected LazyProgressDone", mint)
paint("SnacksDashboardDir SnacksPickerDir SnacksPickerComment WhichKeySeparator", muted)
paint("SnacksPickerDirectory SnacksPickerListTitle", blue, nil, true)
paint("SnacksPickerBorder SnacksPickerInputBorder SnacksPickerListBorder SnacksPickerPreviewBorder WhichKeyBorder", "#43586e", black)
paint("BufferLineFill BufferLineBackground BufferLineSeparator BufferLineSeparatorSelected", muted, black)
paint("BufferLineBufferSelected BufferLineIndicatorSelected", blue, black, true)
paint("BufferLineModified BufferLineModifiedSelected", gold, black, true)
paint("LazyH1 MasonHeader", black, blue, true)
paint("SnacksDashboardIcon", blue)
paint("SnacksDashboardFooter", muted)
paint("SnacksIndent IndentBlanklineChar", "#243141")
paint("SnacksIndentScope", "#549dbc")
paint("BlinkCmpMenu BlinkCmpDoc BlinkCmpSignatureHelp", text, black)
paint("BlinkCmpMenuBorder BlinkCmpDocBorder BlinkCmpSignatureHelpBorder", "#43586e", black)
paint("BlinkCmpMenuSelection", nil, "#233b50")
paint("BlinkCmpLabelMatch", gold, nil, true)
paint("BlinkCmpLabelDetail BlinkCmpLabelDescription", muted)
paint("BlinkCmpSignatureHelpActiveParameter", gold, "#192e40", true)
paint("ErrorMsg", red, black, true)

-- Keep the active editor black and leave syntax colors intact in other panes.
paint("NormalNC", "#bdc9d6", "#0b1016")
paint("TreesitterContext", text, "#101d29")
paint("TreesitterContextLineNumber", blue, "#101d29")
paint("TreesitterContextBottom", nil, "#101d29")
for i, color in ipairs({ "#243141", "#324056", "#273e42", "#393249" }) do
  paint("SnacksIndent" .. i, color)
end
for i, color in ipairs({ blue, gold, violet, mint, "#ff7692", cyan }) do
  paint("PrismBracket" .. i, color)
end

-- Semantic tokens from the language server sit above ordinary syntax.
paint("@lsp.typemod.variable.readonly", gold)
paint("@lsp.typemod.variable.mutable", text)
paint("@lsp.type.struct @lsp.type.class", cyan, nil, true)
paint("@lsp.type.enum", violet, nil, true)
paint("@lsp.type.parameter", ice, nil, false, true)
paint("@prism.pointer", mint, nil, true)
paint("@prism.assignment", copper, nil, true)
paint("@prism.comparison", gold, nil, true)
paint("@prism.logical", violet, nil, true)
paint("@prism.math", ice)
paint("PrismTrailing", nil, "#462025")
