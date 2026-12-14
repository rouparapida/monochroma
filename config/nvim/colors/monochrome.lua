-- Monochrome colorscheme (grayscale)
-- Place: ~/.config/nvim/colors/monochrome.lua

vim.cmd("hi clear")
if vim.fn.exists("syntax_on") == 1 then
  vim.cmd("syntax reset")
end

vim.o.termguicolors = true
vim.g.colors_name = "monochrome"

local p = {
  bg = "#111111",
  bg_alt = "#1a1a1a",
  bg_sel = "#2a2a2a",
  bg_float = "#161616",
  fg = "#d0d0d0",
  fg_dim = "#9a9a9a",
  fg_faint = "#6f6f6f",
  fg_strong = "#f0f0f0",
  border = "#3a3a3a",
  line = "#242424",
  accent = "#cfcfcf",
  white = "#ffffff",
  black = "#000000",
}

local function hi(group, opts)
  vim.api.nvim_set_hl(0, group, opts)
end

-- Editor
hi("Normal", { fg = p.fg, bg = p.bg })
hi("NormalNC", { fg = p.fg_dim, bg = p.bg })
hi("NormalFloat", { fg = p.fg, bg = p.bg_float })
hi("FloatBorder", { fg = p.border, bg = p.bg_float })
hi("FloatTitle", { fg = p.fg_strong, bg = p.bg_float, bold = true })
hi("WinSeparator", { fg = p.border })
hi("SignColumn", { fg = p.fg_faint, bg = p.bg })
hi("LineNr", { fg = p.fg_faint })
hi("CursorLineNr", { fg = p.fg_strong, bold = true })
hi("CursorLine", { bg = p.line })
hi("CursorColumn", { bg = p.line })
hi("ColorColumn", { bg = p.line })
hi("Visual", { bg = p.bg_sel })
hi("Search", { fg = p.black, bg = p.accent, bold = true })
hi("IncSearch", { fg = p.black, bg = p.white, bold = true })
hi("CurSearch", { fg = p.black, bg = p.white, bold = true })
hi("MatchParen", { fg = p.white, bg = p.bg_sel, bold = true })
hi("Pmenu", { fg = p.fg, bg = p.bg_float })
hi("PmenuSel", { fg = p.white, bg = p.bg_sel, bold = true })
hi("PmenuSbar", { bg = p.bg_alt })
hi("PmenuThumb", { bg = p.fg_faint })
hi("StatusLine", { fg = p.fg, bg = p.bg_alt })
hi("StatusLineNC", { fg = p.fg_faint, bg = p.bg_alt })
hi("TabLine", { fg = p.fg_faint, bg = p.bg_alt })
hi("TabLineSel", { fg = p.fg_strong, bg = p.bg, bold = true })
hi("TabLineFill", { bg = p.bg_alt })
hi("WinBar", { fg = p.fg, bg = p.bg, bold = true })
hi("WinBarNC", { fg = p.fg_faint, bg = p.bg })
hi("Folded", { fg = p.fg_dim, bg = p.bg_alt })
hi("FoldColumn", { fg = p.fg_faint, bg = p.bg })
hi("NonText", { fg = "#3a3a3a" })
hi("Whitespace", { fg = "#333333" })
hi("SpecialKey", { fg = "#444444" })
hi("Directory", { fg = p.fg_strong, bold = true })
hi("Title", { fg = p.fg_strong, bold = true })
hi("Question", { fg = p.fg_strong })
hi("MoreMsg", { fg = p.fg })
hi("ModeMsg", { fg = p.fg_strong, bold = true })
hi("WarningMsg", { fg = p.fg_strong, bold = true })
hi("ErrorMsg", { fg = p.white, bold = true })
hi("VertSplit", { fg = p.border })
hi("EndOfBuffer", { fg = p.bg })

-- Syntax (monochrome: use weight/italic/contrast, not hues)
hi("Comment", { fg = p.fg_faint, italic = true })
hi("Constant", { fg = p.fg_strong })
hi("String", { fg = "#b8b8b8" })
hi("Character", { fg = "#b8b8b8" })
hi("Number", { fg = p.fg_strong })
hi("Boolean", { fg = p.fg_strong, bold = true })
hi("Float", { fg = p.fg_strong })
hi("Identifier", { fg = p.fg })
hi("Function", { fg = p.white, bold = true })
hi("Statement", { fg = p.fg_strong, bold = true })
hi("Conditional", { fg = p.fg_strong, bold = true })
hi("Repeat", { fg = p.fg_strong, bold = true })
hi("Label", { fg = p.fg_strong })
hi("Operator", { fg = p.fg })
hi("Keyword", { fg = p.fg_strong, bold = true })
hi("Exception", { fg = p.fg_strong, bold = true })
hi("PreProc", { fg = p.fg_dim })
hi("Include", { fg = p.fg_strong })
hi("Define", { fg = p.fg_dim })
hi("Macro", { fg = p.fg_dim })
hi("Type", { fg = p.fg_strong })
hi("StorageClass", { fg = p.fg_strong })
hi("Structure", { fg = p.fg_strong })
hi("Typedef", { fg = p.fg_strong })
hi("Special", { fg = p.fg_dim })
hi("SpecialComment", { fg = p.fg_dim, italic = true })
hi("Todo", { fg = p.black, bg = p.accent, bold = true })
hi("Underlined", { fg = p.fg_strong, underline = true })
hi("Error", { fg = p.white, bg = "#2a2a2a", bold = true })

-- Diagnostics (keep monochrome but distinguish by style)
hi("DiagnosticError", { fg = p.white })
hi("DiagnosticWarn", { fg = p.accent })
hi("DiagnosticInfo", { fg = p.fg_dim })
hi("DiagnosticHint", { fg = p.fg_faint })
hi("DiagnosticOk", { fg = p.fg })
hi("DiagnosticUnderlineError", { undercurl = true, sp = p.white })
hi("DiagnosticUnderlineWarn", { undercurl = true, sp = p.accent })
hi("DiagnosticUnderlineInfo", { undercurl = true, sp = p.fg_dim })
hi("DiagnosticUnderlineHint", { undercurl = true, sp = p.fg_faint })
hi("DiagnosticVirtualTextError", { fg = p.white, bg = p.bg_alt })
hi("DiagnosticVirtualTextWarn", { fg = p.accent, bg = p.bg_alt })
hi("DiagnosticVirtualTextInfo", { fg = p.fg_dim, bg = p.bg_alt })
hi("DiagnosticVirtualTextHint", { fg = p.fg_faint, bg = p.bg_alt })

-- Git / diff
hi("DiffAdd", { fg = p.fg_strong, bg = "#1f2a1f" })
hi("DiffChange", { fg = p.fg, bg = "#1f1f2a" })
hi("DiffDelete", { fg = p.fg_faint, bg = "#2a1f1f" })
hi("DiffText", { fg = p.white, bg = "#2a2a3a", bold = true })
hi("Added", { fg = p.fg_strong })
hi("Changed", { fg = p.fg })
hi("Removed", { fg = p.fg_faint })

-- Treesitter links
hi("@comment", { link = "Comment" })
hi("@string", { link = "String" })
hi("@number", { link = "Number" })
hi("@boolean", { link = "Boolean" })
hi("@function", { link = "Function" })
hi("@function.call", { link = "Function" })
hi("@function.builtin", { fg = p.white, bold = true })
hi("@method", { link = "Function" })
hi("@method.call", { link = "Function" })
hi("@keyword", { link = "Keyword" })
hi("@keyword.return", { link = "Keyword" })
hi("@conditional", { link = "Conditional" })
hi("@repeat", { link = "Repeat" })
hi("@variable", { fg = p.fg })
hi("@variable.builtin", { fg = p.fg_strong, italic = true })
hi("@property", { fg = p.fg_dim })
hi("@field", { fg = p.fg_dim })
hi("@type", { link = "Type" })
hi("@type.builtin", { fg = p.fg_strong, italic = true })
hi("@constant", { link = "Constant" })
hi("@constant.builtin", { fg = p.fg_strong, bold = true })
hi("@constructor", { fg = p.fg_strong })
hi("@operator", { link = "Operator" })
hi("@punctuation", { fg = p.fg_dim })
hi("@punctuation.bracket", { fg = p.fg_dim })
hi("@punctuation.delimiter", { fg = p.fg_dim })
hi("@tag", { fg = p.fg_strong, bold = true })
hi("@tag.attribute", { fg = p.fg_dim })
hi("@tag.delimiter", { fg = p.fg_faint })

-- LSP semantic tokens (safe defaults)
hi("@lsp.type.class", { link = "Type" })
hi("@lsp.type.function", { link = "Function" })
hi("@lsp.type.method", { link = "Function" })
hi("@lsp.type.parameter", { fg = p.fg, italic = true })
hi("@lsp.type.property", { fg = p.fg_dim })
hi("@lsp.type.variable", { fg = p.fg })

-- Telescope
hi("TelescopeBorder", { fg = p.border, bg = p.bg_float })
hi("TelescopeNormal", { fg = p.fg, bg = p.bg_float })
hi("TelescopeSelection", { fg = p.white, bg = p.bg_sel, bold = true })
hi("TelescopeMatching", { fg = p.white, bold = true })

-- Neo-tree / common UI
hi("NeoTreeNormal", { fg = p.fg, bg = p.bg })
hi("NeoTreeNormalNC", { fg = p.fg_dim, bg = p.bg })
hi("NeoTreeDirectoryName", { fg = p.fg })
hi("NeoTreeDirectoryIcon", { fg = p.fg_dim })
hi("NeoTreeRootName", { fg = p.fg_strong, bold = true })
hi("NeoTreeGitModified", { fg = p.fg_strong })
hi("NeoTreeGitUntracked", { fg = p.fg_dim })

-- Snacks dashboard
hi("SnacksDashboardHeader", { fg = p.fg_strong })
hi("SnacksDashboardIcon", { fg = p.fg_dim })
hi("SnacksDashboardTitle", { fg = p.fg_strong, bold = true })
hi("SnacksDashboardDesc", { fg = p.fg_dim })
hi("SnacksDashboardKey", { fg = p.white, bold = true })
hi("SnacksDashboardFooter", { fg = p.fg_faint })
hi("SnacksDashboardSpecial", { fg = p.accent })
