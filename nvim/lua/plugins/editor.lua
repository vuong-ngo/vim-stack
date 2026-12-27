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

	-- 2. Which-Key (keybinding popup, VeryLazy)
	{
		"folke/which-key.nvim",
		event = "VeryLazy",
		opts = {
			preset = "helix",
			delay = 200,
			win = {
				wo = {
					winblend = 0,
				},
			},
			defer = function(ctx)
				if vim.list_contains({ "d", "y" }, ctx.operator) then
					return true
				end
				return vim.list_contains({ "<C-V>", "V", "v" }, ctx.mode)
			end,
			spec = {
				{ "<leader>c", group = "Code & LSP" },
				{ "<leader>f", group = "Find" },
				{ "<leader>g", group = "Git" },
				{ "<leader>u", group = "UI & Toggles" },
				{ "<leader>x", group = "Diagnostics & Quickfix" },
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
