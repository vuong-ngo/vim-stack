-- ================================================
-- File: ui.lua
-- Colorscheme (Catppuccin Mocha), filetype icons, and inline color highlighting.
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

					-- 2. Snacks dashboard, picker, and explorer groups
					SnacksDashboardLogo1 = { fg = colors.sky, bg = "NONE" },
					SnacksDashboardLogo2 = { fg = colors.sapphire, bg = "NONE" },
					SnacksDashboardLogo3 = { fg = colors.blue, bg = "NONE" },
					SnacksDashboardLogo4 = { fg = colors.lavender, bg = "NONE" },
					SnacksDashboardLogo5 = { fg = colors.mauve, bg = "NONE" },
					SnacksDashboardShadow = { fg = colors.surface1, bg = "NONE" },
					SnacksDashboardHeader = { fg = colors.text, bg = "NONE", bold = true },
					SnacksDashboardIcon = { fg = colors.blue, bg = "NONE" },
					SnacksDashboardKey = { fg = colors.mauve, bg = "NONE", bold = true },
					SnacksDashboardDesc = { fg = colors.text, bg = "NONE" },
					SnacksDashboardTitle = { fg = colors.sky, bg = "NONE", bold = true },
					SnacksDashboardDir = { fg = colors.overlay0, bg = "NONE" },
					SnacksDashboardFile = { fg = colors.subtext0, bg = "NONE" },
					SnacksDashboardFooter = { fg = colors.overlay0, bg = "NONE" },
					SnacksDashboardSpecial = { fg = colors.teal, bg = "NONE", bold = true },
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

					-- Which-Key Hints
					WhichKey = { fg = colors.blue, bold = true },
					WhichKeyNormal = { bg = "NONE" },
					WhichKeyBorder = { bg = "NONE", fg = colors.blue },
					WhichKeyDesc = { fg = colors.text },
					WhichKeyGroup = { fg = colors.mauve },
					WhichKeySeparator = { fg = colors.surface2 },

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

	-- 3. Inline color preview (HEX, RGB, HSL, CSS variables, Tailwind; toggle via :HighlightColors Toggle)
	{
		"brenoprata10/nvim-highlight-colors",
		ft = {
			"css",
			"scss",
			"rasi",
			"html",
			"javascript",
			"javascriptreact",
			"typescript",
			"typescriptreact",
			"lua",
			"json",
			"toml",
			"kdl",
			"conf",
			"ini",
		},
		cmd = { "HighlightColors" },
		opts = {
			render = "virtual", -- 'virtual': display a small colored square inline beside color codes without altering text background
			virtual_symbol = "■",
			virtual_symbol_prefix = "",
			virtual_symbol_suffix = " ",
			virtual_symbol_position = "inline",
			enable_hex = true,
			enable_short_hex = true,
			enable_rgb = true,
			enable_hsl = true,
			enable_var_usage = true,
			enable_named_colors = true,
			enable_tailwind = true,
		},
	},
}
