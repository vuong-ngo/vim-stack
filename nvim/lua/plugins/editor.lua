-- ================================================
-- File: editor.lua
-- Workspace plugins: snacks.nvim, which-key.nvim, and gitsigns.nvim.
-- ================================================

return {
	-- 1. Snacks (essential modules only: bigfile, quickfile, explorer, picker, terminal, indent, scope, words, statuscolumn, input, notifier, toggle, dashboard)
	{
		"folke/snacks.nvim",
		priority = 1000,
		lazy = false,
		init = function()
			vim.g.snacks_animate = false -- Instant UI without animation overhead

			vim.api.nvim_create_autocmd("User", {
				pattern = "VeryLazy",
				callback = function()
					-- Essential toggles under <leader>u (integrated with which-key & statusline)
					Snacks.toggle
						.new({
							id = "autoformat",
							name = "Format on Save",
							get = function()
								return vim.g.autoformat == true
							end,
							set = function(state)
								vim.g.autoformat = state
								vim.cmd.redrawstatus()
							end,
						})
						:map("<leader>uf")

					Snacks.toggle
						.new({
							id = "inlay_hints",
							name = "Inlay Hints",
							get = function()
								return vim.lsp.inlay_hint and vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }) or false
							end,
							set = function(state)
								if vim.lsp.inlay_hint then
									vim.lsp.inlay_hint.enable(state, { bufnr = 0 })
									vim.cmd.redrawstatus()
								end
							end,
						})
						:map("<leader>uh")

					Snacks.toggle.diagnostics():map("<leader>ud")
					Snacks.toggle.option("wrap", { name = "Line Wrap" }):map("<leader>uw")
					Snacks.toggle.option("relativenumber", { name = "Relative Number" }):map("<leader>ur")
					Snacks.toggle.indent():map("<leader>ug")
				end,
			})
		end,
		opts = function()
			return {
				bigfile = { enabled = true },
				dashboard = require("config.dashboard").opts(),
				dim = { enabled = false },
				explorer = {
					enabled = true,
					replace_netrw = true,
					trash = true,
				},
				image = { enabled = false },
				indent = {
					enabled = true,
					animate = { enabled = false },
				},
				input = { enabled = true },
				lazygit = { enabled = false },
				notifier = { enabled = true, timeout = 3000 },
				picker = {
					enabled = true,
					sources = {
						explorer = {
							hidden = true,
							ignored = true,
						},
						files = {
							hidden = true,
						},
						grep = {
							hidden = true,
						},
					},
				},
				quickfile = { enabled = true },
				scope = { enabled = true },
				scratch = { enabled = false },
				scroll = { enabled = false },
				statuscolumn = {
					enabled = true,
					left = { "mark", "sign" },
					right = { "fold", "git" },
					folds = {
						open = false,
						git_hl = true,
					},
				},
				terminal = { enabled = true },
				toggle = { enabled = true },
				words = { enabled = true },
				zen = { enabled = false },
			}
		end,
	},

	-- 2. Which-Key (bottom-right keybinding popup, VeryLazy)
	{
		"folke/which-key.nvim",
		event = "VeryLazy",
		keys = {
			{
				"<leader>?",
				function()
					require("which-key").show({ global = true })
				end,
				desc = "All Keymaps (Which-Key)",
			},
		},
		opts = {
			preset = "helix",
			delay = function(ctx)
				return ctx.plugin and 0 or 200
			end,
			defer = function()
				return false
			end,
			plugins = {
				marks = true,
				registers = true,
				spelling = { enabled = true, suggestions = 20 },
				presets = {
					operators = true,
					motions = true,
					text_objects = true,
					windows = true,
					nav = true,
					z = true,
					g = true,
				},
			},
			win = {
				col = -1,
				row = -1,
				border = "rounded",
				title = true,
				title_pos = "left",
				wo = {
					winblend = 0,
				},
			},
			spec = {
				-- Leader groups
				{ "<leader>c", group = "Code & LSP", icon = "󰘦 " },
				{ "<leader>f", group = "Find", icon = " " },
				{ "<leader>g", group = "Git", icon = " " },
				{ "<leader>u", group = "UI & Toggles", icon = "󰔡 " },
				{ "<leader>x", group = "Diagnostics & Quickfix", icon = "󱖫 " },

				-- Built-in Vim prefix groups
				{ "[", group = "Prev", icon = " " },
				{ "]", group = "Next", icon = " " },
				{ "g", group = "Goto & Comment", icon = "󰁔 " },
				{ "z", group = "Fold & View", icon = " " },
				{ "<C-w>", group = "Windows & Tmux", icon = " " },
				{ "a", group = "Around", mode = { "o", "x" } },
				{ "i", group = "Inside", mode = { "o", "x" } },

				-- Built-in Vim g* commands missing from default preset
				{
					mode = { "n", "x" },
					preset = true,
					{ "gc", desc = "Comment operator" },
					{ "gcc", desc = "Toggle line comment", mode = "n" },
					{ "gJ", desc = "Join lines without space" },
					{ "gj", desc = "Down (visual line)" },
					{ "gk", desc = "Up (visual line)" },
					{ "g0", desc = "Start of visual line" },
					{ "g$", desc = "End of visual line" },
					{ "g^", desc = "First non-blank (visual line)" },
					{ "g*", desc = "Search partial word forward", mode = "n" },
					{ "g#", desc = "Search partial word backward", mode = "n" },
					{ "ga", desc = "Show char ASCII/hex value", mode = "n" },
					{ "g<C-g>", desc = "Word / line / byte count" },
					{ "gq", desc = "Format lines (text width)" },
				},

				-- Built-in Neovim 0.11+ bracket navigation ([ / ])
				{
					mode = "n",
					preset = true,
					{ "[d", desc = "Prev diagnostic" },
					{ "]d", desc = "Next diagnostic" },
					{ "[D", desc = "First diagnostic" },
					{ "]D", desc = "Last diagnostic" },
					{ "[b", desc = "Prev buffer" },
					{ "]b", desc = "Next buffer" },
					{ "[B", desc = "First buffer" },
					{ "]B", desc = "Last buffer" },
					{ "[c", desc = "Prev diff change" },
					{ "]c", desc = "Next diff change" },
					{ "[l", desc = "Prev location item" },
					{ "]l", desc = "Next location item" },
					{ "[L", desc = "First location item" },
					{ "]L", desc = "Last location item" },
					{ "[Q", desc = "First quickfix item" },
					{ "]Q", desc = "Last quickfix item" },
					{ "[t", desc = "Prev tag" },
					{ "]t", desc = "Next tag" },
					{ "[T", desc = "First tag" },
					{ "]T", desc = "Last tag" },
					{ "[a", desc = "Prev arg file" },
					{ "]a", desc = "Next arg file" },
					{ "[A", desc = "First arg file" },
					{ "]A", desc = "Last arg file" },
					{ "[<Space>", desc = "Add blank line above" },
					{ "]<Space>", desc = "Add blank line below" },
					{ "[i", desc = "Top of indent scope" },
					{ "]i", desc = "Bottom of indent scope" },
				},

				-- Built-in Vim <C-w> window commands missing from default preset
				{
					mode = "n",
					preset = true,
					{ "<C-w>c", desc = "Close window" },
					{ "<C-w>n", desc = "New empty horizontal split" },
					{ "<C-w>p", desc = "Previous window" },
					{ "<C-w>W", desc = "Prev window (cycle)" },
					{ "<C-w>r", desc = "Rotate windows down/right" },
					{ "<C-w>R", desc = "Rotate windows up/left" },
					{ "<C-w>z", desc = "Close preview window" },
				},

				-- Extra text objects (Snacks.scope & GitSigns)
				{
					mode = { "o", "x" },
					preset = true,
					{ "ii", desc = "Inner indent scope" },
					{ "ai", desc = "Around indent scope" },
					{ "ih", desc = "Git hunk" },
				},
			},
		},
	},

	-- 3. GitSigns (gutter diff markers, hunk/buffer actions, and line blame under <leader>g)
	{
		"lewis6991/gitsigns.nvim",
		event = { "BufReadPost", "BufNewFile" },
		opts = {
			signs = {
				add = { text = "▎" },
				change = { text = "▎" },
				delete = { text = "" },
				topdelete = { text = "" },
				changedelete = { text = "▎" },
			},
			on_attach = function(bufnr)
				local gs = package.loaded.gitsigns
				local function map(mode, l, r, opts)
					opts = opts or {}
					opts.buffer = bufnr
					vim.keymap.set(mode, l, r, opts)
				end

				-- Hunk navigation
				map("n", "]h", function()
					if vim.wo.diff then
						vim.cmd.normal({ "]c", bang = true })
					else
						gs.nav_hunk("next")
					end
				end, { desc = "Next Git Hunk" })

				map("n", "[h", function()
					if vim.wo.diff then
						vim.cmd.normal({ "[c", bang = true })
					else
						gs.nav_hunk("prev")
					end
				end, { desc = "Previous Git Hunk" })

				-- Hunk & buffer actions (grouped around <leader>g)
				map("n", "<leader>ga", gs.stage_hunk, { desc = "Stage Hunk" })
				map("x", "<leader>ga", function()
					gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
				end, { desc = "Stage Selected Lines" })
				map("n", "<leader>gA", gs.stage_buffer, { desc = "Stage Buffer" })
				map("n", "<leader>gu", gs.undo_stage_hunk, { desc = "Undo Stage Hunk" })
				map("n", "<leader>gr", gs.reset_hunk, { desc = "Reset Hunk" })
				map("x", "<leader>gr", function()
					gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
				end, { desc = "Reset Selected Lines" })
				map("n", "<leader>gR", gs.reset_buffer, { desc = "Reset Buffer" })
				map("n", "<leader>gb", function()
					gs.blame_line({ full = true })
				end, { desc = "Line Blame" })
				map("n", "<leader>gp", gs.preview_hunk, { desc = "Preview Hunk" })
				map("n", "<leader>gd", gs.diffthis, { desc = "Diff Current File" })

				-- Hunk text object (e.g. vih, dih, yih)
				map({ "o", "x" }, "ih", ":<C-U>Gitsigns select_hunk<CR>", { desc = "Select Git Hunk" })
			end,
		},
	},
}
