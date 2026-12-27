-- ================================================
-- File: dashboard.lua
-- Start screen overview for Snacks.dashboard (Catppuccin Mocha, bg = NONE).
-- 3D outlined logo, version/cwd/branch metadata, quick actions, and startup timer.
-- ================================================

local M = {}

local function truncate(s, max_w)
	if vim.fn.strdisplaywidth(s) <= max_w then
		return s
	end
	local chars = vim.fn.strcharpart(s, 0, math.max(1, max_w - 1))
	while vim.fn.strdisplaywidth(chars) > max_w - 1 and #chars > 0 do
		chars = vim.fn.strcharpart(chars, 0, vim.fn.strchars(chars) - 1)
	end
	return chars .. "…"
end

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

local function logo_section()
	-- 55x6 3D outlined NEOVIM wordmark (teal->lavender face, blue->mauve outline)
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
		"SnacksDashboardOutline3",
	}
	local outline_hls = {
		"SnacksDashboardOutline1",
		"SnacksDashboardOutline1",
		"SnacksDashboardOutline2",
		"SnacksDashboardOutline2",
		"SnacksDashboardOutline3",
		"SnacksDashboardOutline3",
	}

	local text = {}
	for r, line in ipairs(rows) do
		local face_hl = face_hls[r]
		local out_hl = outline_hls[r]
		local pos = 1
		local len = #line
		while pos <= len do
			local b = line:byte(pos)
			local char_len = (b >= 240 and 4) or (b >= 224 and 3) or (b >= 192 and 2) or 1
			local ch = line:sub(pos, pos + char_len - 1)
			local hl = ch == "█" and face_hl or (ch == " " and "SnacksDashboardNormal" or out_hl)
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

local function status_line_section()
	local v = vim.version()
	local ver = string.format("%d.%d.%d", v.major, v.minor, v.patch)
	local cwd = truncate(vim.fn.fnamemodify(vim.fn.getcwd(), ":t"), 20)
	local branch = read_git_branch()

	local text = {
		{ " ", hl = "SnacksDashboardMetaVerIcon" },
		{ ver, hl = "SnacksDashboardMetaVer" },
		{ "  ·  ", hl = "SnacksDashboardMetaSep" },
		{ "󰉋 ", hl = "SnacksDashboardMetaDirIcon" },
		{ cwd, hl = "SnacksDashboardMetaDir" },
	}
	if branch then
		table.insert(text, { "  ·  ", hl = "SnacksDashboardMetaSep" })
		table.insert(text, { " " .. truncate(branch, 18), hl = "SnacksDashboardMetaGit" })
	end

	return { align = "center", text = text, padding = 2 }
end

function M.opts()
	return {
		enabled = true,
		width = 56,
		formats = {
			key = function(item)
				return {
					{ "[", hl = "SnacksDashboardBracket" },
					{ item.key, hl = "SnacksDashboardKey" },
					{ "]", hl = "SnacksDashboardBracket" },
				}
			end,
		},
		preset = {
			keys = {
				{ icon = " ", key = "f", desc = "Find Files", action = ":lua Snacks.picker.files({ hidden = true })" },
				{ icon = " ", key = "g", desc = "Live Grep", action = ":lua Snacks.picker.grep()" },
				{ icon = "󰙅 ", key = "e", desc = "Explorer", action = ":Lex" },
				{ icon = "󰋚 ", key = "r", desc = "Recent Files", action = ":lua Snacks.picker.recent()" },
				{ icon = "󰏖 ", key = "m", desc = "Mason", action = ":Mason" },
				{ icon = "󰒲 ", key = "l", desc = "Lazy", action = ":Lazy" },
				{ icon = " ", key = "q", desc = "Quit", action = ":qa" },
			},
		},
		sections = {
			logo_section,
			status_line_section,
			{ section = "keys", indent = 1, gap = 0, padding = 2 },
			{ section = "startup", icon = "󱐋 ", padding = 0 },
		},
	}
end

return M
