-- ================================================
-- File: editor.lua
-- Workspace tools: snacks.nvim (dashboard, explorer, pickers, terminal), which-key.nvim, and gitsigns.nvim.
-- ================================================

local function read_git_branch()
	local git_entry = vim.fs.find(".git", { path = vim.fn.getcwd(), upward = true })[1]
	if not git_entry then
		return nil
	end
	local head_path = git_entry .. "/HEAD"
	if vim.fn.filereadable(head_path) == 0 then
		local f = io.open(git_entry, "r")
		if f then
			local first = f:read("*l") or ""
			f:close()
			local target = first:match("^gitdir:%s*(.+)$")
			if target then
				if not target:match("^/") then
					target = vim.fn.fnamemodify(git_entry, ":h") .. "/" .. target
				end
				head_path = target .. "/HEAD"
			end
		end
	end
	local f = io.open(head_path, "r")
	if not f then
		return nil
	end
	local line = f:read("*l") or ""
	f:close()
	local branch = line:match("^ref:%s*refs/heads/(.+)$") or line:sub(1, 7)
	return branch ~= "" and branch or nil
end

local function dashboard_logo_section()
	-- 55x6 NEOVIM wordmark: vertical Catppuccin Mocha gradient on '█' faces + muted 3D shadow on box-drawing chars
	local rows = {
		"███╗   ██╗ ███████╗  ██████╗  ██╗   ██╗ ██╗ ███╗   ███╗",
		"████╗  ██║ ██╔════╝ ██╔═══██╗ ██║   ██║ ██║ ████╗ ████║",
		"██╔██╗ ██║ █████╗   ██║   ██║ ██║   ██║ ██║ ██╔████╔██║",
		"██║╚██╗██║ ██╔══╝   ██║   ██║ ╚██╗ ██╔╝ ██║ ██║╚██╔╝██║",
		"██║ ╚████║ ███████╗ ╚██████╔╝  ╚████╔╝  ██║ ██║ ╚═╝ ██║",
		"╚═╝  ╚═══╝ ╚══════╝  ╚═════╝    ╚═══╝   ╚═╝ ╚═╝     ╚═╝",
	}
	local face_hls = {
		"SnacksDashboardLogo1",
		"SnacksDashboardLogo2",
		"SnacksDashboardLogo3",
		"SnacksDashboardLogo4",
		"SnacksDashboardLogo5",
		"SnacksDashboardShadow",
	}

	local text = {}
	for r, line in ipairs(rows) do
		local face_hl = face_hls[r]
		local pos = 1
		local len = #line
		while pos <= len do
			local b = line:byte(pos)
			local char_len = (b >= 240 and 4) or (b >= 224 and 3) or (b >= 192 and 2) or 1
			local ch = line:sub(pos, pos + char_len - 1)
			local hl = ch == "█" and face_hl or (ch == " " and "SnacksDashboardNormal" or "SnacksDashboardShadow")
			local prev = text[#text]
			if prev and prev.hl == hl and not prev[1]:find("\n", 1, true) then
				prev[1] = prev[1] .. ch
			else
				table.insert(text, { ch, hl = hl })
			end
			pos = pos + char_len
		end
		if r < #rows then
			text[#text][1] = text[#text][1] .. "\n"
		end
	end

	return { align = "center", text = text, padding = 1 }
end

local function dashboard_subtitle_section()
	local v = vim.version()
	local ver = string.format("%d.%d.%d", v.major, v.minor, v.patch)
	local cwd = vim.fn.fnamemodify(vim.fn.getcwd(), ":t")
	local branch = read_git_branch()

	local text = {
		{ "◆ ", hl = "SnacksDashboardIcon" },
		{ ver, hl = "SnacksDashboardFooter" },
		{ "  ·  ", hl = "SnacksDashboardDir" },
		{ "󰉋 " .. cwd, hl = "SnacksDashboardDesc" },
	}
	if branch then
		table.insert(text, { "  ·  ", hl = "SnacksDashboardDir" })
		table.insert(text, { " " .. branch, hl = "SnacksDashboardKey" })
	end

	return { align = "center", text = text, padding = 2 }
end

return {
	-- 1. Snacks (dashboard, explorer, pickers, terminal, bigfile, notifier, scratch)
	{
		"folke/snacks.nvim",
		priority = 1000,
		lazy = false,
		opts = {
			dashboard = {
				enabled = true,
				width = 56,
				preset = {
					keys = {
						{ icon = " ", key = "f", desc = "Find File", action = ":lua Snacks.picker.files({ hidden = true })" },
						{ icon = "󰙅 ", key = "e", desc = "Explorer", action = ":Lex" },
						{ icon = " ", key = "g", desc = "Live Grep", action = ":lua Snacks.picker.grep()" },
						{ icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
						{ icon = " ", key = "c", desc = "Config", action = ":lua Snacks.picker.files({ cwd = vim.fn.stdpath('config') })" },
						{ icon = "󰏖 ", key = "m", desc = "Mason", action = ":Mason" },
						{ icon = "󰒲 ", key = "l", desc = "Lazy", action = ":Lazy" },
						{ icon = " ", key = "q", desc = "Quit", action = ":qa" },
					},
				},
				sections = {
					dashboard_logo_section,
					dashboard_subtitle_section,
					{ section = "keys", gap = 0, padding = 1 },
					{ section = "startup" },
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
			notifier = { enabled = true, timeout = 3000 },
		},
	},

	-- 2. Which-Key (keybinding popup)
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
				{ "<leader>u", group = "UI & Toggles" },
				{ "<leader>x", group = "Diagnostics" },
			},
		},
	},

	-- 3. GitSigns (gutter diff markers, hunk actions, and line blame)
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
}
