-- ================================================
-- Script: editor.lua
-- Description: Configures workspace navigation and editor utilities, including Snacks dashboard/explorer/pickers/terminal/bigfile, Which-Key popup, and GitSigns gutter integration.
-- ================================================

return {
	-- 1. Snacks Suite (Dashboard, Explorer, Pickers, Terminal, Bigfile)
	{
		"folke/snacks.nvim",
		priority = 1000,
		lazy = false,
		opts = {
			dashboard = {
				enabled = true,
				preset = {
					header = [[
███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗
████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║
██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║
██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║
██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║
╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝
----= (づ｡◕‿‿◕｡)づ =----
                    ]],
					keys = {
						{
							icon = " ",
							key = "f",
							desc = "Find File (Ctrl+P)",
							action = ":lua Snacks.dashboard.pick('files')",
						},
						{ icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
						{
							icon = " ",
							key = "g",
							desc = "Find Text (Grep)",
							action = ":lua Snacks.dashboard.pick('grep')",
						},
						{
							icon = " ",
							key = "r",
							desc = "Recent Files",
							action = ":lua Snacks.dashboard.pick('recent')",
						},
						{
							icon = " ",
							key = "c",
							desc = "Config",
							action = ":lua Snacks.dashboard.pick('files', {cwd = vim.fn.stdpath('config')})",
						},
						{ icon = " ", key = "q", desc = "Quit", action = ":qa" },
					},
				},
			},
			bigfile = { enabled = true },
			explorer = { enabled = true, replace_netrw = true },
			indent = { enabled = true },
			input = { enabled = true },
			lazygit = { enabled = false }, -- Disabled: Git is managed in external terminal
			picker = {
				enabled = true,
				sources = {
					explorer = {
						hidden = true, -- Show dotfiles (.env, .gitignore, etc.)
						ignored = true, -- Show files ignored by .gitignore / .ignore
						win = {
							list = {
								keys = {
									["m"] = "", -- Disable duplicate Move; use 'r' (Rename/Move) only
									["r"] = "explorer_rename",
								},
							},
						},
					},
					files = {
						hidden = true, -- Show dotfiles in file search
					},
				},
			},
			quickfile = { enabled = true },
			scope = { enabled = true },
			scratch = { enabled = true },
			scroll = { enabled = false }, -- Instant scrolling
			terminal = { enabled = true },
			words = { enabled = true },
			zen = { enabled = true },
			notifier = { enabled = true, timeout = 3000 },
		},
	},

	-- 2. Which-Key (Compact Right-Corner Keybinding Popup Guide)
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
				{ "<leader>f", group = "Find & Symbols" },
				{ "<leader>g", group = "Git & Diff" },
				{ "<leader>s", group = "Search & Replace" },
				{ "<leader>t", group = "Tmux & Runner" },
				{ "<leader>u", group = "UI & Toggles" },
				{ "<leader>x", group = "Diagnostics" },
			},
		},
	},

	-- 3. Git Signs (Gutter status indicators, line blame, hunk navigation)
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

				-- Hunk actions (stage, undo stage, reset, preview, blame, diff)
				map("n", "<leader>ga", gs.stage_hunk, { desc = "Stage Git Hunk" })
				map("v", "<leader>ga", function()
					gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
				end, { desc = "Stage Selected Lines" })
				map("n", "<leader>gu", gs.undo_stage_hunk, { desc = "Undo Stage Hunk" })
				map("n", "<leader>gr", gs.reset_hunk, { desc = "Reset Git Hunk" })
				map("v", "<leader>gr", function()
					gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
				end, { desc = "Reset Selected Lines" })
				map("n", "<leader>gb", function()
					gs.blame_line({ full = true })
				end, { desc = "Git Line Blame" })
				map("n", "<leader>gp", gs.preview_hunk, { desc = "Preview Git Hunk" })
				map("n", "<leader>gd", gs.diffthis, { desc = "Git Diff This" })

				-- Hunk text object (e.g. vih, dih, yih)
				map({ "o", "x" }, "ih", ":<C-U>Gitsigns select_hunk<CR>", { desc = "Select Git Hunk" })
			end,
		},
	},

	-- 4. Grug-Far (Workspace-wide Ripgrep Search & Replace with Live Preview)
	{
		"MagicDuck/grug-far.nvim",
		cmd = "GrugFar",
		keys = {
			{
				"<leader>sr",
				function()
					local grug = require("grug-far")
					local ext = vim.bo.buftype == "" and vim.fn.expand("%:e") or ""
					grug.open({
						transient = true,
						prefills = {
							filesFilter = ext ~= "" and ("*." .. ext) or nil,
						},
					})
				end,
				mode = "n",
				desc = "Search & Replace (Project)",
			},
			{
				"<leader>sr",
				function()
					require("grug-far").with_visual_selection({ transient = true })
				end,
				mode = "x",
				desc = "Search & Replace Selection",
			},
			{
				"<leader>sR",
				function()
					require("grug-far").open({ transient = true })
				end,
				mode = "n",
				desc = "Search & Replace (All Files)",
			},
		},
		opts = {
			headerMaxWidth = 80,
		},
	},

	-- 5. Diffview (Full Multi-file Git Diff, 3-Way Merge Conflicts & File History)
	{
		"sindrets/diffview.nvim",
		cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory" },
		keys = {
			{ "<leader>gv", "<cmd>DiffviewOpen<CR>", desc = "Diffview Open (Working Tree)" },
			{ "<leader>gh", "<cmd>DiffviewFileHistory %<CR>", desc = "Diffview Current File History" },
			{ "<leader>gH", "<cmd>DiffviewFileHistory<CR>", desc = "Diffview Repo History" },
			{ "<leader>gq", "<cmd>DiffviewClose<CR>", desc = "Diffview Close" },
		},
		opts = {
			enhanced_diff_hl = true,
			view = {
				merge_tool = {
					layout = "diff3_mixed",
				},
			},
		},
	},

	-- 6. Todo Comments (Highlight & Search TODO/FIXME/HACK/NOTE across Workspace)
	{
		"folke/todo-comments.nvim",
		event = { "BufReadPost", "BufNewFile" },
		dependencies = { "nvim-lua/plenary.nvim" },
		keys = {
			{
				"]t",
				function()
					require("todo-comments").jump_next()
				end,
				desc = "Next Todo Comment",
			},
			{
				"[t",
				function()
					require("todo-comments").jump_prev()
				end,
				desc = "Previous Todo Comment",
			},
			{
				"<leader>ft",
				function()
					Snacks.picker.todo_comments()
				end,
				desc = "Search TODO / FIXME",
			},
		},
		opts = {},
	},
}
