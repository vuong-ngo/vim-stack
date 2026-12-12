-- ================================================
-- Script: coding.lua
-- Description: Configures autocompletion via Blink.cmp, Mini.pairs, Mini.ai textobjects, Nvim-Surround, and Treesitter autotag.
-- ================================================

return {
	-- 1. Mini.pairs (Auto-close brackets, quotes, and parentheses)
	{
		"echasnovski/mini.pairs",
		event = "InsertEnter",
		opts = {
			modes = { insert = true, command = false, terminal = false },
			skip_unbalanced = true,
			markdown = true,
		},
	},

	-- 2. Mini.ai (Enhanced a/i textobjects: quotes, brackets, arguments, function calls)
	{
		"echasnovski/mini.ai",
		event = "VeryLazy",
		opts = {
			n_lines = 500,
		},
	},

	-- 3. Nvim-Surround (ys/cs/ds in normal mode, S in visual; preserves pure Vim s/S)
	{
		"kylechui/nvim-surround",
		version = "*",
		event = "VeryLazy",
		opts = {},
	},

	-- 4. Auto-close & auto-rename HTML / JSX / TSX / XML tags
	{
		"windwp/nvim-ts-autotag",
		event = { "BufReadPost", "BufNewFile" },
		opts = {},
	},

	-- 5. Blink.cmp (Ultra-fast Rust-backed Autocomplete Engine)
	{
		"saghen/blink.cmp",
		event = "InsertEnter",
		version = "*",
		dependencies = "rafamadriz/friendly-snippets",
		opts = {
			keymap = {
				preset = "super-tab",
				["<CR>"] = { "accept", "fallback" },
				["<Tab>"] = { "select_and_accept", "snippet_forward", "fallback" },
				["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
				["<Up>"] = { "select_prev", "fallback" },
				["<Down>"] = { "select_next", "fallback" },
				["<C-p>"] = { "select_prev", "fallback_to_mappings" },
				["<C-n>"] = { "select_next", "fallback_to_mappings" },
				["<C-space>"] = { "show", "show_documentation", "hide_documentation" },
				["<C-e>"] = { "hide", "fallback" },
				["<C-u>"] = { "scroll_documentation_up", "fallback" },
				["<C-d>"] = { "scroll_documentation_down", "fallback" },
			},
			appearance = {
				nerd_font_variant = "mono",
			},
			sources = {
				default = { "lsp", "path", "snippets", "buffer" },
				per_filetype = {
					lua = { inherit_defaults = true, "lazydev" },
				},
				providers = {
					lazydev = {
						name = "LazyDev",
						module = "lazydev.integrations.blink",
						score_offset = 100,
					},
				},
			},
			signature = {
				enabled = true,
				window = { border = "rounded" },
			},
			completion = {
				documentation = { auto_show = true, auto_show_delay_ms = 200 },
				menu = { border = "rounded" },
				ghost_text = { enabled = true },
				list = {
					selection = {
						preselect = false,
						auto_insert = false,
					},
				},
			},
		},
	},
}
