-- Keep Carbonfox's plugin integrations, then apply Prism's own palette.
require("nightfox.config").set_fox("carbonfox")
require("nightfox").load()
vim.g.colors_name = "prism"

local black, text, muted = "#000000", "#f1f5fa", "#93a4b5"
local copper, ice, blue, cyan = "#ff975c", "#b6e5ff", "#55dfff", "#97baff"
local green, gold, orange, red = "#b4eb78", "#ffd65c", "#ffd288", "#ff7373"
local function paint(groups, fg, bg, bold, italic)
  for group in groups:gmatch("%S+") do
    vim.api.nvim_set_hl(0, group, { fg = fg, bg = bg, bold = bold, italic = italic })
  end
end

-- Text, gutters and navigation
paint("Normal NormalNC NormalFloat SignColumn FoldColumn EndOfBuffer NeoTreeNormal NeoTreeNormalNC SnacksNormal SnacksNormalNC", text, black)
paint("LineNr LineNrAbove LineNrBelow", "#8294a7", black)
paint("CursorLineNr", gold, black, true)
paint("CursorLine CursorColumn", nil, "#0e171f")
paint("WinSeparator FloatBorder SnacksWinSeparator", "#61748d", black)
paint("NonText Whitespace IndentBlanklineChar SnacksIndent", "#425168")
paint("Visual VisualNOS", nil, "#233b50")
paint("Pmenu StatusLine TabLine", text, "#101925")
paint("StatusLineNC TabLineFill", muted, black)
paint("PmenuSel TabLineSel WildMenu", black, blue, true)
paint("Search", black, "#ffe596")
paint("CurSearch IncSearch", black, copper, true)
paint("MatchParen", "#ffffff", "#294f64", true)

-- Syntax, Tree-sitter and language server tokens
paint("Comment @comment @lsp.type.comment", muted)
paint("Identifier @variable @lsp.type.variable", text)
paint("Statement Keyword Conditional Repeat Exception @keyword @keyword.function @keyword.return @keyword.conditional @keyword.repeat @keyword.modifier @keyword.exception @keyword.operator @keyword.type @keyword.coroutine @keyword.conditional.ternary @lsp.type.keyword", copper, nil, true)
paint("PreProc Include Macro @keyword.import @keyword.directive @function.macro @lsp.type.macro", ice)
paint("Function @function @function.call @function.method @function.method.call @lsp.type.function @lsp.type.method", blue, nil, true)
paint("@function.builtin @variable.builtin @lsp.type.builtin", ice, nil, true)
paint("Type Structure Typedef @type @type.builtin @type.definition @lsp.type.type @lsp.type.struct @lsp.type.enum @lsp.type.class", cyan)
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
paint("LspReferenceRead LspReferenceText LspReferenceWrite", nil, "#192e40")
paint("LspInlayHint", muted, "#0e171f")
paint("DiagnosticUnnecessary", muted)
paint("PmenuMatch SnacksPickerMatch TelescopeMatching", gold, nil, true)
paint("PmenuMatchSel", black, blue, true)
paint("NeoTreeCursorLine SnacksPickerListCursorLine TelescopeSelection", nil, "#192e40")
paint("Directory NeoTreeDirectoryName Title", blue, nil, true)
paint("Folded", ice, "#0e171f")

-- Chain levels repeat only after six distinct accents.
for i, color in ipairs({blue, gold, "#c59aff", "#54ebad", "#ff889e", "#93baff"}) do
  paint("@prism.level" .. i, color, nil, true)
end

-- Navigation: cyan headings, gold actions, violet icons, mint feedback.
local violet, mint = "#c59aff", "#54ebad"
paint("SnacksDashboardNormal SnacksPickerNormal SnacksPickerList SnacksPickerInput SnacksPickerPreview WhichKeyNormal LazyNormal MasonNormal", text, black)
paint("SnacksDashboardHeader SnacksDashboardTitle SnacksPickerTitle SnacksPickerInputTitle SnacksPickerPreviewTitle FloatTitle WhichKeyTitle", blue, nil, true)
paint("SnacksDashboardKey SnacksPickerPrompt WhichKey LazyButtonActiveKey", gold, nil, true)
paint("SnacksDashboardIcon WhichKeyGroup SnacksPickerTree", violet, nil, true)
paint("SnacksDashboardDesc SnacksDashboardFile SnacksPickerFile WhichKeyDesc", text)
paint("SnacksDashboardFooter SnacksPickerSelected LazyProgressDone", mint)
paint("SnacksDashboardDir SnacksPickerDir SnacksPickerComment WhichKeySeparator", muted)
paint("SnacksPickerDirectory SnacksPickerListTitle", blue, nil, true)
paint("SnacksPickerBorder SnacksPickerInputBorder SnacksPickerListBorder SnacksPickerPreviewBorder WhichKeyBorder", "#61748d", black)
paint("BufferLineFill BufferLineBackground BufferLineSeparator BufferLineSeparatorSelected", muted, black)
paint("BufferLineBufferSelected BufferLineIndicatorSelected", blue, black, true)
paint("BufferLineModified BufferLineModifiedSelected", gold, black, true)
paint("LazyH1 MasonHeader", black, blue, true)
