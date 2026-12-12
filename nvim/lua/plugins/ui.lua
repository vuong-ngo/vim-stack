-- ================================================
-- Script: ui.lua
-- Description: Configures visual appearance, including Catppuccin Mocha theme with full transparency, Lualine statusline, and inline color highlighting.
-- ================================================

return {
	-- 1. Theme & Colorscheme (Catppuccin Mocha with 100% Terminal Transparency)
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
					-- 1. Pure Terminal Transparency (Matching Explorer)
					Normal = { bg = "NONE" },
					NormalNC = { bg = "NONE" },
					NormalFloat = { bg = "NONE", fg = "#f4f4f5" },
					FloatBorder = { bg = "NONE", fg = "#3f3f46" },
					FloatTitle = { bg = "NONE", fg = "#e4e4e7", bold = true },
					MsgArea = { bg = "NONE", fg = "#f4f4f5" },

					SignColumn = { bg = "NONE" },
					FoldColumn = { bg = "NONE" },
					LineNr = { bg = "NONE", fg = "#71717a" },
					CursorLineNr = { bg = "NONE", fg = "#e4e4e7", bold = true },
					EndOfBuffer = { bg = "NONE" },
					WinSeparator = { bg = "NONE", fg = "#27272a" },

					StatusLine = { bg = "NONE" },
					StatusLineNC = { bg = "NONE" },

					TabLine = { bg = "NONE", fg = "#6c7086" },
					TabLineFill = { bg = "NONE" },
					TabLineSel = { bg = "NONE", fg = "#cdd6f4", bold = true, underline = true },

					-- 2. Snacks Suite & Explorer Transparency
					SnacksPicker = { bg = "NONE" },
					SnacksPickerBorder = { fg = "#3f3f46", bg = "NONE" },
					SnacksPickerTitle = { fg = "#e4e4e7", bg = "NONE", bold = true },
					SnacksNormal = { bg = "NONE" },
					SnacksNormalNC = { bg = "NONE" },
					SnacksPickerList = { bg = "NONE" },
					SnacksPickerInput = { bg = "NONE" },
					SnacksPickerPreview = { bg = "NONE" },

					-- 3. Unified Graphite Hints (LSP Inlay, Diagnostics & Ghost Text)
					DiagnosticHint = { fg = "#a1a1aa", bg = "NONE" },
					DiagnosticVirtualTextHint = { bg = "NONE", fg = "#71717a", italic = true },
					DiagnosticFloatingHint = { fg = "#a1a1aa", bg = "NONE" },
					DiagnosticSignHint = { fg = "#a1a1aa", bg = "NONE" },

					DiagnosticInfo = { fg = "#38bdf8", bg = "NONE" },
					DiagnosticVirtualTextInfo = { bg = "NONE", fg = "#71717a", italic = true },
					DiagnosticWarn = { fg = "#f59e0b", bg = "NONE" },
					DiagnosticVirtualTextWarn = { bg = "NONE", fg = "#f59e0b", italic = true },
					DiagnosticError = { fg = "#f43f5e", bg = "NONE" },
					DiagnosticVirtualTextError = { bg = "NONE", fg = "#f43f5e", italic = true },

					-- Inlay hints (type/parameter hints in code)
					LspInlayHint = { bg = "NONE", fg = "#71717a", italic = true },

					-- Completion ghost text hints (Blink.cmp)
					BlinkCmpGhostText = { fg = "#71717a", italic = true },

					-- Completion Menu & Documentation Popups
					BlinkCmpMenu = { bg = "NONE" },
					BlinkCmpMenuBorder = { bg = "NONE", fg = "#3f3f46" },
					BlinkCmpMenuSelection = { bg = "#27272a", fg = "#ffffff", bold = true },
					BlinkCmpDoc = { bg = "NONE" },
					BlinkCmpDocBorder = { bg = "NONE", fg = "#3f3f46" },
					BlinkCmpDocSeparator = { bg = "NONE", fg = "#27272a" },
					BlinkCmpLabel = { fg = "#f4f4f5" },
					BlinkCmpLabelMatch = { fg = "#ffffff", bold = true },
					BlinkCmpLabelDetail = { fg = "#71717a" },
					BlinkCmpLabelDescription = { fg = "#71717a" },
					BlinkCmpKind = { fg = "#a1a1aa" },

					-- Popup Menu (Pmenu)
					Pmenu = { bg = "NONE", fg = "#f4f4f5" },
					PmenuSel = { bg = "#3f3f46", fg = colors.text, bold = true },
					PmenuBorder = { bg = "NONE", fg = "#3f3f46" },
					PmenuSbar = { bg = "NONE" },
					PmenuThumb = { bg = "#3f3f46" },

					-- Which-Key Hints
					WhichKey = { fg = "#e4e4e7", bold = true },
					WhichKeyNormal = { bg = "NONE" },
					WhichKeyBorder = { bg = "NONE", fg = "#3f3f46" },
					WhichKeyDesc = { fg = "#f4f4f5" },
					WhichKeyGroup = { fg = "#a1a1aa" },
					WhichKeySeparator = { fg = "#52525b" },

					-- CursorLine: soft translucent gray wash matching any dark terminal background
					CursorLine = { bg = "#222222" },

					-- Treesitter Sticky Context (Pure Graphite transparent separator)
					TreesitterContext = { bg = "NONE" },
					TreesitterContextLineNumber = { bg = "NONE", fg = "#71717a" },
					TreesitterContextBottom = { sp = "#27272a", underline = true },

					-- Diffview transparency
					DiffviewNormal = { bg = "NONE" },
					DiffviewFilePanelTitle = { fg = "#e4e4e7", bold = true },
				}
			end,
		},
		config = function(_, opts)
			require("catppuccin").setup(opts)
			vim.cmd.colorscheme("catppuccin-mocha")
		end,
	},

	-- 2. Lualine Statusline (Catppuccin Mocha - 100% Transparent, Clear Mode & Full Info)
	{
		"nvim-lualine/lualine.nvim",
		event = "VeryLazy",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		opts = function()
			local function mode_hl(fg)
				return {
					a = { bg = "NONE", fg = fg, gui = "bold" },
					b = { bg = "NONE", fg = "#a6adc8" },
					c = { bg = "NONE", fg = "#cdd6f4" },
					x = { bg = "NONE", fg = "#a6adc8" },
					y = { bg = "NONE", fg = "#a6adc8" },
					z = { bg = "NONE", fg = "#cdd6f4", gui = "bold" },
				}
			end

			local transparent_theme = {
				normal = mode_hl("#89b4fa"),
				insert = mode_hl("#f9e2af"),
				visual = mode_hl("#cba6f7"),
				replace = mode_hl("#f38ba8"),
				command = mode_hl("#89dceb"),
				terminal = mode_hl("#a6e3a1"),
				inactive = {
					a = { bg = "NONE", fg = "#585b70" },
					b = { bg = "NONE", fg = "#585b70" },
					c = { bg = "NONE", fg = "#585b70" },
					x = { bg = "NONE", fg = "#585b70" },
					y = { bg = "NONE", fg = "#585b70" },
					z = { bg = "NONE", fg = "#585b70" },
				},
			}

			return {
				options = {
					theme = transparent_theme,
					section_separators = { left = "", right = "" },
					component_separators = { left = "", right = "" },
					globalstatus = true,
					disabled_filetypes = { statusline = { "dashboard", "alpha", "ministarter", "snacks_dashboard" } },
				},
				sections = {
					lualine_a = {
						{ "mode", fmt = string.upper, padding = { left = 1, right = 2 } },
					},
					lualine_b = {
						{ "branch", icon = "", color = { fg = "#cba6f7", gui = "bold" }, padding = { left = 0, right = 2 } },
						{
							"diff",
							colored = true,
							diff_color = {
								added = { fg = "#a6e3a1" },
								modified = { fg = "#f9e2af" },
								removed = { fg = "#f38ba8" },
							},
							symbols = { added = "+", modified = "~", removed = "-" },
							padding = { left = 0, right = 2 },
						},
					},
					lualine_c = {
						{
							"filename",
							path = 1,
							color = { fg = "#cdd6f4", gui = "bold" },
							symbols = { modified = " o", readonly = " ro" },
							padding = { left = 0, right = 2 },
						},
						{
							"diagnostics",
							colored = true,
							diagnostics_color = {
								error = { fg = "#f38ba8", gui = "bold" },
								warn = { fg = "#f9e2af" },
								info = { fg = "#89dceb" },
								hint = { fg = "#94e2d5" },
							},
							symbols = { error = "E:", warn = "W:", info = "I:", hint = "H:" },
							padding = { left = 0, right = 1 },
						},
					},
					lualine_x = {
						{
							function()
								return vim.g.autoformat and "FMT" or ""
							end,
							color = { fg = "#fab387", gui = "bold" },
							padding = { left = 1, right = 2 },
						},
						{
							function()
								local clients = vim.lsp.get_clients({ bufnr = 0 })
								if #clients == 0 then
									return ""
								end
								local names = {}
								for _, client in ipairs(clients) do
									table.insert(names, client.name)
								end
								return table.concat(names, ",")
							end,
							color = { fg = "#94e2d5" },
							padding = { left = 0, right = 2 },
						},
						{
							"filetype",
							colored = false,
							icons_enabled = false,
							color = { fg = "#89b4fa" },
							padding = { left = 0, right = 2 },
						},
						{
							"encoding",
							fmt = string.upper,
							color = { fg = "#6c7086" },
							padding = { left = 0, right = 1 },
						},
						{
							"fileformat",
							symbols = { unix = "LF", dos = "CRLF", mac = "CR" },
							color = { fg = "#6c7086" },
							padding = { left = 0, right = 2 },
						},
					},
					lualine_y = {
						{ "progress", color = { fg = "#a6adc8" }, padding = { left = 0, right = 2 } },
					},
					lualine_z = {
						{ "location", color = { fg = "#cdd6f4", gui = "bold" }, padding = { left = 0, right = 1 } },
					},
				},
			}
		end,
	},

	-- 3. Color Highlighting (Hex, RGB, HSL, CSS Variables; toggle via :HighlightColors Toggle)
	{
		"brenoprata10/nvim-highlight-colors",
		ft = { "css", "scss", "rasi", "html", "javascript", "typescript", "lua", "json", "toml", "kdl", "conf", "ini" },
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
			enable_tailwind = false,
		},
	},
}
