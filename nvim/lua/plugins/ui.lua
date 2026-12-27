-- ================================================
-- File: ui.lua
-- Minimal UI: Catppuccin Mocha (transparent) and lazy-loaded filetype icons.
-- ================================================

return {
	-- 1. Colorscheme (Catppuccin Mocha, transparent background)
	{
		"catppuccin/nvim",
		name = "catppuccin",
		lazy = false,
		priority = 1000,
		opts = {
			flavour = "mocha",
			transparent_background = true,
			float = { transparent = true },
			term_colors = true,
			auto_integrations = true,
			integrations = {
				blink_cmp = true,
				mason = true,
				gitsigns = true,
				treesitter = true,
				which_key = true,
				native_lsp = { enabled = true },
			},
			custom_highlights = function(colors)
				return {
					-- 1. Core editor, floating windows, and bars (bg = NONE inherits terminal background)
					Normal = { bg = "NONE" },
					NormalNC = { bg = "NONE" },
					NormalFloat = { bg = "NONE", fg = colors.text },
					FloatBorder = { bg = "NONE", fg = colors.blue },
					FloatTitle = { bg = "NONE", fg = colors.blue, bold = true },
					LazyNormal = { bg = "NONE", fg = colors.text },
					MsgArea = { bg = "NONE", fg = colors.text },

					SignColumn = { bg = "NONE" },
					FoldColumn = { bg = "NONE" },
					LineNr = { bg = "NONE", fg = colors.overlay0 },
					CursorLineNr = { bg = "NONE", fg = colors.text, bold = true },
					EndOfBuffer = { bg = "NONE" },
					WinSeparator = { bg = "NONE", fg = colors.overlay0 },

					StatusLine = { bg = "NONE", fg = colors.subtext0 },
					StatusLineNC = { bg = "NONE", fg = colors.overlay0 },

					TabLine = { bg = "NONE", fg = colors.overlay0 },
					TabLineFill = { bg = "NONE" },
					TabLineSel = { bg = "NONE", fg = colors.text, bold = true },

					-- 2. Snacks dashboard, picker, explorer, indent, statuscolumn & notifier
					SnacksDashboardLogo1 = { fg = colors.teal, bg = "NONE", bold = true },
					SnacksDashboardLogo2 = { fg = colors.sky, bg = "NONE", bold = true },
					SnacksDashboardLogo3 = { fg = colors.sapphire, bg = "NONE", bold = true },
					SnacksDashboardLogo4 = { fg = colors.blue, bg = "NONE", bold = true },
					SnacksDashboardLogo5 = { fg = colors.lavender, bg = "NONE", bold = true },
					SnacksDashboardOutline1 = { fg = colors.blue, bg = "NONE" },
					SnacksDashboardOutline2 = { fg = colors.lavender, bg = "NONE" },
					SnacksDashboardOutline3 = { fg = colors.mauve, bg = "NONE" },
					SnacksDashboardHeader = { fg = colors.text, bg = "NONE", bold = true },
					SnacksDashboardIcon = { fg = colors.blue, bg = "NONE" },
					SnacksDashboardBracket = { fg = colors.surface2, bg = "NONE" },
					SnacksDashboardKey = { fg = colors.mauve, bg = "NONE", bold = true },
					SnacksDashboardDesc = { fg = colors.text, bg = "NONE" },
					SnacksDashboardTitle = { fg = colors.blue, bg = "NONE", bold = true },
					SnacksDashboardDir = { fg = colors.overlay0, bg = "NONE" },
					SnacksDashboardFile = { fg = colors.subtext0, bg = "NONE" },
					SnacksDashboardFooter = { fg = colors.overlay0, bg = "NONE" },
					SnacksDashboardSpecial = { fg = colors.teal, bg = "NONE", bold = true },
					SnacksDashboardMetaVerIcon = { fg = colors.blue, bg = "NONE" },
					SnacksDashboardMetaVer = { fg = colors.subtext0, bg = "NONE" },
					SnacksDashboardMetaDirIcon = { fg = colors.teal, bg = "NONE" },
					SnacksDashboardMetaDir = { fg = colors.text, bg = "NONE", bold = true },
					SnacksDashboardMetaGit = { fg = colors.mauve, bg = "NONE", bold = true },
					SnacksDashboardMetaSep = { fg = colors.surface2, bg = "NONE" },
					SnacksPicker = { bg = "NONE" },
					SnacksPickerBorder = { fg = colors.blue, bg = "NONE" },
					SnacksPickerBoxBorder = { fg = colors.blue, bg = "NONE" },
					SnacksPickerInputBorder = { fg = colors.blue, bg = "NONE" },
					SnacksPickerListBorder = { fg = colors.blue, bg = "NONE" },
					SnacksPickerPreviewBorder = { fg = colors.blue, bg = "NONE" },
					SnacksPickerTitle = { fg = colors.blue, bg = "NONE", bold = true },
					SnacksPickerInputTitle = { fg = colors.blue, bg = "NONE", bold = true },
					SnacksPickerPreviewTitle = { fg = colors.blue, bg = "NONE", bold = true },
					SnacksInputBorder = { fg = colors.blue, bg = "NONE" },
					SnacksInputTitle = { fg = colors.blue, bg = "NONE", bold = true },
					SnacksNormal = { bg = "NONE" },
					SnacksNormalNC = { bg = "NONE" },
					SnacksPickerList = { bg = "NONE" },
					SnacksPickerInput = { bg = "NONE" },
					SnacksPickerPreview = { bg = "NONE" },
					SnacksIndent = { fg = colors.surface1, bg = "NONE" },
					SnacksIndentScope = { fg = colors.blue, bg = "NONE" },
					SnacksStatusColumnMark = { fg = colors.mauve, bg = "NONE", bold = true },
					SnacksNotifierInfo = { bg = "NONE", fg = colors.text },
					SnacksNotifierWarn = { bg = "NONE", fg = colors.text },
					SnacksNotifierError = { bg = "NONE", fg = colors.text },
					SnacksNotifierDebug = { bg = "NONE", fg = colors.subtext0 },
					SnacksNotifierTrace = { bg = "NONE", fg = colors.subtext0 },
					SnacksNotifierBorderInfo = { bg = "NONE", fg = colors.blue },
					SnacksNotifierBorderWarn = { bg = "NONE", fg = colors.yellow },
					SnacksNotifierBorderError = { bg = "NONE", fg = colors.red },
					SnacksNotifierBorderDebug = { bg = "NONE", fg = colors.overlay0 },
					SnacksNotifierBorderTrace = { bg = "NONE", fg = colors.mauve },
					SnacksNotifierHistory = { bg = "NONE", fg = colors.text },
					SnacksNotifierHistoryTitle = { bg = "NONE", fg = colors.blue, bold = true },

					-- 3. Diagnostics and inline hints
					DiagnosticHint = { fg = colors.teal, bg = "NONE" },
					DiagnosticVirtualTextHint = { bg = "NONE", fg = colors.overlay0, italic = true },
					DiagnosticFloatingHint = { fg = colors.teal, bg = "NONE" },
					DiagnosticSignHint = { fg = colors.teal, bg = "NONE" },

					DiagnosticInfo = { fg = colors.sky, bg = "NONE" },
					DiagnosticVirtualTextInfo = { bg = "NONE", fg = colors.overlay0, italic = true },
					DiagnosticWarn = { fg = colors.yellow, bg = "NONE" },
					DiagnosticVirtualTextWarn = { bg = "NONE", fg = colors.yellow, italic = true },
					DiagnosticError = { fg = colors.red, bg = "NONE" },
					DiagnosticVirtualTextError = { bg = "NONE", fg = colors.red, italic = true },

					-- Inlay hints (type/parameter hints in code)
					LspInlayHint = { bg = "NONE", fg = colors.overlay0, italic = true },

					-- Completion ghost text hints (Blink.cmp)
					BlinkCmpGhostText = { fg = colors.overlay0, italic = true },

					-- Completion Menu & Documentation Popups
					BlinkCmpMenu = { bg = "NONE" },
					BlinkCmpMenuBorder = { bg = "NONE", fg = colors.blue },
					BlinkCmpMenuSelection = { bg = "#1e2030", fg = colors.text, bold = true },
					BlinkCmpDoc = { bg = "NONE" },
					BlinkCmpDocBorder = { bg = "NONE", fg = colors.blue },
					BlinkCmpDocSeparator = { bg = "NONE", fg = colors.overlay0 },
					BlinkCmpLabel = { fg = colors.text },
					BlinkCmpLabelMatch = { fg = colors.blue, bold = true },
					BlinkCmpLabelDetail = { fg = colors.overlay0 },
					BlinkCmpLabelDescription = { fg = colors.overlay0 },
					BlinkCmpKind = { fg = colors.subtext0 },

					-- Popup Menu (Pmenu)
					Pmenu = { bg = "NONE", fg = colors.text },
					PmenuSel = { bg = "#1e2030", fg = colors.text, bold = true },
					PmenuBorder = { bg = "NONE", fg = colors.blue },
					PmenuSbar = { bg = "NONE" },
					PmenuThumb = { bg = colors.overlay0 },

					-- Which-Key Hints (bottom-right popup)
					WhichKey = { fg = colors.sapphire, bg = "NONE", bold = true },
					WhichKeyNormal = { bg = "NONE" },
					WhichKeyBorder = { bg = "NONE", fg = colors.sapphire },
					WhichKeyTitle = { bg = "NONE", fg = colors.sapphire, bold = true },
					WhichKeyDesc = { fg = colors.text, bg = "NONE" },
					WhichKeyGroup = { fg = colors.mauve, bg = "NONE", bold = true },
					WhichKeySeparator = { fg = colors.surface2, bg = "NONE" },
					WhichKeyValue = { fg = colors.overlay0, bg = "NONE" },

					-- Active line highlight
					CursorLine = { bg = "#1e2030" },
				}
			end,
		},
		config = function(_, opts)
			require("catppuccin").setup(opts)
			vim.cmd.colorscheme("catppuccin-mocha")
		end,
	},

	-- 2. Filetype icons (loaded on demand by tabline, statusline, and Snacks picker)
	{
		"nvim-tree/nvim-web-devicons",
		lazy = true,
	},
}
