-- ================================================
-- File: statusline.lua
-- Transparent global statusline (Catppuccin Mocha, bg = NONE):
--   Left:  ▍  MODE ·  branch +~- · Icon File ●  Diagnostics
--   Right: [Search / Selection / Toggles] · 󰒋 LSP · 󰌒 Indent · UTF-8 LF · Ln:Col · % ▐
-- ================================================

local M = {}

local EXCLUDED_FT = {
	dashboard = true,
	alpha = true,
	ministarter = true,
	snacks_dashboard = true,
}

local SPECIAL_FT = {
	snacks_picker_list = "Explorer",
	snacks_picker_input = "Search",
	snacks_picker_preview = "Preview",
	snacks_terminal = "Terminal",
	snacks_notif_history = "Notifications",
	netrw = "Explorer",
	help = "Help",
	man = "Man",
	qf = "Quickfix",
	lazy = "Lazy",
	mason = "Mason",
	checkhealth = "Checkhealth",
}

local FALLBACK_PALETTE = {
	surface2 = "#585b70",
	overlay0 = "#6c7086",
	subtext0 = "#a6adc8",
	text = "#cdd6f4",
	sapphire = "#74c7ec",
	lavender = "#b4befe",
	blue = "#89b4fa",
	green = "#a6e3a1",
	mauve = "#cba6f7",
	red = "#f38ba8",
	yellow = "#f9e2af",
	teal = "#94e2d5",
	sky = "#89dceb",
	peach = "#fab387",
}

local function get_palette()
	local ok, palettes = pcall(require, "catppuccin.palettes")
	if ok and palettes then
		local p = palettes.get_palette("mocha")
		if p then
			return p
		end
	end
	return FALLBACK_PALETTE
end

local MODE_HL = {
	normal = "StlModeNormal",
	insert = "StlModeInsert",
	visual = "StlModeVisual",
	replace = "StlModeReplace",
	command = "StlModeCommand",
	terminal = "StlModeTerminal",
}

local MODE_MAP = {
	n = { label = "NORMAL", short = "N", group = "normal" },
	no = { label = "NORMAL", short = "N", group = "normal" },
	nov = { label = "NORMAL", short = "N", group = "normal" },
	noV = { label = "NORMAL", short = "N", group = "normal" },
	["no\22"] = { label = "NORMAL", short = "N", group = "normal" },
	niI = { label = "NORMAL", short = "N", group = "normal" },
	niR = { label = "NORMAL", short = "N", group = "normal" },
	niV = { label = "NORMAL", short = "N", group = "normal" },
	nt = { label = "NORMAL", short = "N", group = "normal" },
	ntT = { label = "NORMAL", short = "N", group = "normal" },

	i = { label = "INSERT", short = "I", group = "insert" },
	ic = { label = "INSERT", short = "I", group = "insert" },
	ix = { label = "INSERT", short = "I", group = "insert" },

	v = { label = "VISUAL", short = "V", group = "visual" },
	vs = { label = "VISUAL", short = "V", group = "visual" },
	V = { label = "V-LINE", short = "VL", group = "visual" },
	Vs = { label = "V-LINE", short = "VL", group = "visual" },
	["\22"] = { label = "V-BLK", short = "VB", group = "visual" },
	["\22s"] = { label = "V-BLK", short = "VB", group = "visual" },
	s = { label = "SELECT", short = "S", group = "visual" },
	S = { label = "S-LINE", short = "SL", group = "visual" },
	["\19"] = { label = "S-BLK", short = "SB", group = "visual" },

	R = { label = "REPLACE", short = "R", group = "replace" },
	Rc = { label = "REPLACE", short = "R", group = "replace" },
	Rx = { label = "REPLACE", short = "R", group = "replace" },
	Rv = { label = "REPLACE", short = "R", group = "replace" },
	Rvc = { label = "REPLACE", short = "R", group = "replace" },
	Rvx = { label = "REPLACE", short = "R", group = "replace" },

	c = { label = "COMMAND", short = "C", group = "command" },
	cv = { label = "COMMAND", short = "C", group = "command" },
	ce = { label = "COMMAND", short = "C", group = "command" },
	r = { label = "PROMPT", short = "P", group = "command" },
	rm = { label = "MORE", short = "M", group = "command" },
	["r?"] = { label = "CONFIRM", short = "?", group = "command" },
	["!"] = { label = "SHELL", short = "!", group = "command" },

	t = { label = "TERMINAL", short = "T", group = "terminal" },
}

local ft_icon_hl_cache = {}
local devicons_mod = false

local function get_devicons()
	if devicons_mod == false then
		local ok, mod = pcall(require, "nvim-web-devicons")
		devicons_mod = ok and mod or nil
	end
	return devicons_mod
end

local function get_ft_icon_hl(color)
	if not color or color == "" then
		return "StlFile"
	end
	local key = color:gsub("#", "")
	if not ft_icon_hl_cache[key] then
		local group = "StlFtIcon_" .. key
		vim.api.nvim_set_hl(0, group, { bg = "NONE", fg = color })
		ft_icon_hl_cache[key] = group
	end
	return ft_icon_hl_cache[key]
end

local function apply_highlights()
	local hl = vim.api.nvim_set_hl
	local p = get_palette()
	ft_icon_hl_cache = {}

	-- Base transparent statusline bar (inherits terminal background)
	hl(0, "StatusLine", { bg = "NONE", fg = p.subtext0 })
	hl(0, "StatusLineNC", { bg = "NONE", fg = p.overlay0 })
	hl(0, "StlFill", { bg = "NONE" })
	hl(0, "StlSep", { fg = p.surface2 or FALLBACK_PALETTE.surface2, bg = "NONE" })

	-- Mode accent colors (synced with Starship & Tmux Pastel Minimalist palette)
	local mode_colors = {
		Normal = p.blue or FALLBACK_PALETTE.blue,
		Insert = p.green or FALLBACK_PALETTE.green,
		Visual = p.mauve or FALLBACK_PALETTE.mauve,
		Replace = p.red or FALLBACK_PALETTE.red,
		Command = p.peach or FALLBACK_PALETTE.peach,
		Terminal = p.sky or FALLBACK_PALETTE.sky,
	}
	for name, col in pairs(mode_colors) do
		hl(0, "StlMode" .. name, { fg = col, bg = "NONE", bold = true })
	end

	-- Macro recording alert
	hl(0, "StlRec", { fg = p.red, bg = "NONE", bold = true })

	-- Git segment (synced with Starship: branch=mauve, mod=yellow, add=green, del=red)
	hl(0, "StlGitBranch", { fg = p.mauve or FALLBACK_PALETTE.mauve, bg = "NONE", bold = true })
	hl(0, "StlGitAdd", { fg = p.green, bg = "NONE", bold = true })
	hl(0, "StlGitMod", { fg = p.yellow, bg = "NONE", bold = true })
	hl(0, "StlGitDel", { fg = p.red, bg = "NONE", bold = true })

	-- Metadata segment
	hl(0, "StlLsp", { fg = p.green, bg = "NONE", bold = true })
	hl(0, "StlIndent", { fg = p.subtext0, bg = "NONE" })
	hl(0, "StlMeta", { fg = p.overlay1 or p.overlay0, bg = "NONE" })
	hl(0, "StlMetaWarn", { fg = p.peach, bg = "NONE", bold = true })

	-- File, diagnostics & contextual badges
	hl(0, "StlFile", { fg = p.text, bg = "NONE", bold = true })
	hl(0, "StlFileSpecial", { fg = p.subtext0, bg = "NONE", bold = true })
	hl(0, "StlFileMod", { fg = p.peach, bg = "NONE", bold = true })
	hl(0, "StlFileRo", { fg = p.red, bg = "NONE" })

	hl(0, "StlDiagErr", { fg = p.red, bg = "NONE", bold = true })
	hl(0, "StlDiagWarn", { fg = p.yellow, bg = "NONE", bold = true })
	hl(0, "StlDiagInfo", { fg = p.sky, bg = "NONE" })
	hl(0, "StlDiagHint", { fg = p.teal, bg = "NONE" })

	hl(0, "StlSearch", { fg = p.peach, bg = "NONE", bold = true })
	hl(0, "StlSelection", { fg = p.mauve, bg = "NONE", bold = true })
	hl(0, "StlInlay", { fg = p.sky, bg = "NONE", bold = true })
	hl(0, "StlFmt", { fg = p.teal, bg = "NONE", bold = true })
end

local function escape_stl(s)
	return (s:gsub("%%", "%%%%"))
end

-- Zero-subprocess fallback to read .git/HEAD before gitsigns attaches
local git_head_cache = {}
local function read_git_head_fallback(dir)
	if not dir or dir == "" then
		return nil
	end
	if git_head_cache[dir] ~= nil then
		return git_head_cache[dir] or nil
	end
	local git_entry = vim.fs.find(".git", { path = dir, upward = true })[1]
	if not git_entry then
		git_head_cache[dir] = false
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
		git_head_cache[dir] = false
		return nil
	end
	local line = f:read("*l") or ""
	f:close()
	local branch = line:match("^ref:%s*refs/heads/(.+)$") or line:sub(1, 7)
	git_head_cache[dir] = (branch ~= "" and branch) or false
	return git_head_cache[dir] or nil
end

local function git_block()
	local gs = vim.b.gitsigns_status_dict
	local branch = gs and gs.head or vim.b.gitsigns_head
	if not branch or branch == "" then
		local bufname = vim.api.nvim_buf_get_name(0)
		local dir = bufname ~= "" and vim.fn.fnamemodify(bufname, ":p:h") or vim.fn.getcwd()
		branch = read_git_head_fallback(dir)
	end
	if not branch or branch == "" then
		return nil
	end

	local parts = { "%#StlGitBranch# " .. escape_stl(branch) }
	if gs then
		local diffs = {}
		if gs.added and gs.added > 0 then
			table.insert(diffs, "%#StlGitAdd#+" .. gs.added)
		end
		if gs.changed and gs.changed > 0 then
			table.insert(diffs, "%#StlGitMod#~" .. gs.changed)
		end
		if gs.removed and gs.removed > 0 then
			table.insert(diffs, "%#StlGitDel#-" .. gs.removed)
		end
		if #diffs > 0 then
			table.insert(parts, " " .. table.concat(diffs, " "))
		end
	end
	return table.concat(parts)
end

local function file_icon_prefix(ft, path)
	local devicons = get_devicons()
	if not devicons then
		return ""
	end
	local icon, color
	if path ~= "" then
		icon, color = devicons.get_icon_color(vim.fn.fnamemodify(path, ":t"), vim.fn.fnamemodify(path, ":e"), { default = false })
	end
	if not icon and ft ~= "" then
		icon, color = devicons.get_icon_color_by_filetype(ft, { default = false })
	end
	if icon and icon ~= "" then
		return "%#" .. get_ft_icon_hl(color) .. "#" .. icon .. " "
	end
	return ""
end

local function file_segment(ft)
	local special = SPECIAL_FT[ft]
	if special then
		return "%#StlFileSpecial#" .. special
	end

	local path = vim.api.nvim_buf_get_name(0)
	local display
	if path == "" then
		display = "[No Name]"
	elseif vim.o.columns < 105 then
		display = vim.fn.fnamemodify(path, ":t")
	else
		display = vim.fn.fnamemodify(path, ":~:.")
	end

	local parts = { file_icon_prefix(ft, path) .. "%#StlFile#" .. escape_stl(display) }
	if vim.bo.modified then
		table.insert(parts, "%#StlFileMod# ●")
	end
	if vim.bo.buftype == "" and (vim.bo.readonly or not vim.bo.modifiable) then
		table.insert(parts, "%#StlFileRo# 󰌾")
	end
	return table.concat(parts)
end

local function diag_segment()
	local counts = vim.diagnostic.count(0)
	local err = counts[vim.diagnostic.severity.ERROR] or 0
	local warn = counts[vim.diagnostic.severity.WARN] or 0
	local info = counts[vim.diagnostic.severity.INFO] or 0
	local hint = counts[vim.diagnostic.severity.HINT] or 0

	local diag = {}
	if err > 0 then
		table.insert(diag, "%#StlDiagErr# " .. err)
	end
	if warn > 0 then
		table.insert(diag, "%#StlDiagWarn# " .. warn)
	end
	if info > 0 then
		table.insert(diag, "%#StlDiagInfo# " .. info)
	end
	if hint > 0 then
		table.insert(diag, "%#StlDiagHint#󰌵 " .. hint)
	end
	if #diag == 0 then
		return nil
	end
	return table.concat(diag, " ")
end

local function search_segment()
	if vim.v.hlsearch == 0 or vim.fn.getcmdtype() ~= "" then
		return nil
	end
	local ok, sc = pcall(vim.fn.searchcount, { maxcount = 999, timeout = 50 })
	if not ok or not sc or not sc.total or sc.total == 0 then
		return nil
	end
	local total = (sc.incomplete == 1 or sc.total > sc.maxcount) and (">" .. sc.maxcount) or tostring(sc.total)
	return "%#StlSearch# " .. sc.current .. "/" .. total
end

local function selection_segment(m_code)
	if m_code ~= "v" and m_code ~= "V" and m_code ~= "\22" then
		return nil
	end
	local l1, l2 = vim.fn.line("v"), vim.fn.line(".")
	local lines = math.abs(l2 - l1) + 1
	if m_code == "V" then
		return "%#StlSelection#󰒆 " .. lines .. "L"
	elseif m_code == "\22" then
		local c1, c2 = vim.fn.virtcol("v"), vim.fn.virtcol(".")
		local cols = math.abs(c2 - c1) + 1
		return "%#StlSelection#󰒆 " .. lines .. "L×" .. cols .. "C"
	else
		if lines > 1 then
			return "%#StlSelection#󰒆 " .. lines .. "L"
		end
		local c1, c2 = vim.fn.col("v"), vim.fn.col(".")
		local chars = math.abs(c2 - c1) + 1
		return "%#StlSelection#󰒆 " .. chars .. "C"
	end
end

local function inlay_hints_enabled()
	if not vim.lsp.inlay_hint then
		return false
	end
	local ok, enabled = pcall(vim.lsp.inlay_hint.is_enabled, { bufnr = 0 })
	return ok and enabled == true
end

local function meta_block()
	local items = {}

	if vim.o.columns >= 85 then
		local clients = vim.lsp.get_clients({ bufnr = 0 })
		if #clients > 0 then
			local seen, names = {}, {}
			for _, c in ipairs(clients) do
				if not seen[c.name] then
					seen[c.name] = true
					table.insert(names, c.name)
				end
			end
			table.insert(items, "%#StlLsp#󰒋 " .. escape_stl(table.concat(names, ",")))
		end
	end

	if vim.o.columns >= 95 then
		local sw = vim.bo.shiftwidth > 0 and vim.bo.shiftwidth or vim.bo.tabstop
		local label = vim.bo.expandtab and tostring(sw) or ("T" .. sw)
		table.insert(items, "%#StlIndent#󰌒 " .. label)
	end

	local enc = (vim.bo.fileencoding ~= "" and vim.bo.fileencoding or vim.o.encoding):upper()
	local ff_map = { unix = "LF", dos = "CRLF", mac = "CR" }
	local ff = ff_map[vim.bo.fileformat] or vim.bo.fileformat:upper()
	local non_default = (enc ~= "UTF-8") or (ff ~= "LF")
	if non_default then
		table.insert(items, "%#StlMetaWarn#" .. enc .. " " .. ff)
	elseif vim.o.columns >= 120 then
		table.insert(items, "%#StlMeta#" .. enc .. " " .. ff)
	end

	if #items == 0 then
		return nil
	end
	return table.concat(items, " %#StlSep#· ")
end

local function position_block(mode_hl)
	local cur_line = vim.fn.line(".")
	local cur_col = vim.fn.col(".")
	local total_lines = vim.fn.line("$")
	local win_h = vim.api.nvim_win_get_height(0)

	local progress
	if total_lines <= win_h then
		progress = "All"
	elseif cur_line == 1 then
		progress = "Top"
	elseif cur_line >= total_lines then
		progress = "Bot"
	else
		progress = string.format("%d%%%%", math.floor(cur_line * 100 / total_lines))
	end

	local body = vim.o.columns < 80
			and string.format("%d:%d", cur_line, cur_col)
		or string.format("%d:%d · %s", cur_line, cur_col, progress)
	return "%#" .. mode_hl .. "#" .. body .. " ▐%#StlFill#"
end

function M.render()
	local ft = vim.bo.filetype
	if EXCLUDED_FT[ft] then
		return "%#StlFill#"
	end

	local m_code = vim.api.nvim_get_mode().mode
	local mode = MODE_MAP[m_code] or MODE_MAP[m_code:sub(1, 1)] or MODE_MAP.n
	local mode_hl = MODE_HL[mode.group] or MODE_HL.normal
	local mode_text = vim.o.columns < 80 and mode.short or (" " .. mode.label)
	local sep = " %#StlSep#· %#StlFill#"

	-- Left cluster: ▍ Mode · [Rec] · Git · Icon File ●  Diagnostics
	local left = { "%#" .. mode_hl .. "#▍ " .. mode_text .. "%#StlFill#" }

	local rec = vim.fn.reg_recording()
	if rec ~= "" then
		table.insert(left, "%#StlRec#󰑋 @" .. escape_stl(rec) .. "%#StlFill#")
	end

	local git = git_block()
	if git then
		table.insert(left, git)
	end

	local file_part = file_segment(ft)
	local diag = diag_segment()
	if diag then
		file_part = file_part .. "  " .. diag
	end
	table.insert(left, file_part)

	-- Right cluster: [Contextual Badges] · [Meta] · Pos ▐
	local right = {}
	local is_special = SPECIAL_FT[ft] ~= nil or vim.bo.buftype ~= ""

	local badges = {}
	local search = search_segment()
	if search then
		table.insert(badges, search)
	end
	local sel = selection_segment(m_code)
	if sel then
		table.insert(badges, sel)
	end
	if not is_special then
		if inlay_hints_enabled() then
			table.insert(badges, "%#StlInlay#󰅴 IH")
		end
		if vim.g.autoformat == true then
			table.insert(badges, "%#StlFmt#󰉼 FMT")
		end
	end
	if #badges > 0 then
		table.insert(right, table.concat(badges, "  "))
	end

	if not is_special then
		local meta = meta_block()
		if meta then
			table.insert(right, meta)
		end
	end

	table.insert(right, position_block(mode_hl))

	return "%#StlFill#" .. table.concat(left, sep) .. "%#StlFill#%<%=" .. table.concat(right, sep)
end

function M.setup()
	apply_highlights()

	vim.opt.laststatus = 3
	vim.opt.showmode = false
	vim.opt.statusline = "%!v:lua.NativeStatusline()"

	_G.NativeStatusline = M.render

	local group = vim.api.nvim_create_augroup("NativeStatusline", { clear = true })

	vim.api.nvim_create_autocmd("ColorScheme", {
		group = group,
		callback = apply_highlights,
	})

	vim.api.nvim_create_autocmd(
		{ "DiagnosticChanged", "LspAttach", "LspDetach", "BufEnter", "ModeChanged", "RecordingEnter" },
		{
			group = group,
			callback = function()
				vim.cmd.redrawstatus()
			end,
		}
	)

	vim.api.nvim_create_autocmd("RecordingLeave", {
		group = group,
		callback = function()
			vim.schedule(function()
				vim.cmd.redrawstatus()
			end)
		end,
	})

	vim.api.nvim_create_autocmd("DirChanged", {
		group = group,
		callback = function()
			git_head_cache = {}
			vim.cmd.redrawstatus()
		end,
	})

	vim.api.nvim_create_autocmd("User", {
		group = group,
		pattern = "GitSignsUpdate",
		callback = function()
			git_head_cache = {}
			vim.cmd.redrawstatus()
		end,
	})
end

return M
