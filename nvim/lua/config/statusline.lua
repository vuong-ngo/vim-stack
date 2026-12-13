-- ================================================
-- File: statusline.lua
-- Global statusline: mode, macro recording, Git status, file path, diagnostics, search/selection, toggles, LSP, filetype, indentation, encoding, and cursor position.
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
	surface1 = "#45475a",
	overlay0 = "#6c7086",
	subtext0 = "#a6adc8",
	text = "#cdd6f4",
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

local MODE_MAP = {
	n = { label = "NORMAL", short = "N", hl = "StlModeNormal" },
	no = { label = "NORMAL", short = "N", hl = "StlModeNormal" },
	nov = { label = "NORMAL", short = "N", hl = "StlModeNormal" },
	noV = { label = "NORMAL", short = "N", hl = "StlModeNormal" },
	["no\22"] = { label = "NORMAL", short = "N", hl = "StlModeNormal" },
	niI = { label = "NORMAL", short = "N", hl = "StlModeNormal" },
	niR = { label = "NORMAL", short = "N", hl = "StlModeNormal" },
	niV = { label = "NORMAL", short = "N", hl = "StlModeNormal" },
	nt = { label = "NORMAL", short = "N", hl = "StlModeNormal" },
	ntT = { label = "NORMAL", short = "N", hl = "StlModeNormal" },

	i = { label = "INSERT", short = "I", hl = "StlModeInsert" },
	ic = { label = "INSERT", short = "I", hl = "StlModeInsert" },
	ix = { label = "INSERT", short = "I", hl = "StlModeInsert" },

	v = { label = "VISUAL", short = "V", hl = "StlModeVisual" },
	vs = { label = "VISUAL", short = "V", hl = "StlModeVisual" },
	V = { label = "V-LINE", short = "VL", hl = "StlModeVisual" },
	Vs = { label = "V-LINE", short = "VL", hl = "StlModeVisual" },
	["\22"] = { label = "V-BLK", short = "VB", hl = "StlModeVisual" },
	["\22s"] = { label = "V-BLK", short = "VB", hl = "StlModeVisual" },
	s = { label = "SELECT", short = "S", hl = "StlModeVisual" },
	S = { label = "S-LINE", short = "SL", hl = "StlModeVisual" },
	["\19"] = { label = "S-BLK", short = "SB", hl = "StlModeVisual" },

	R = { label = "REPLACE", short = "R", hl = "StlModeReplace" },
	Rc = { label = "REPLACE", short = "R", hl = "StlModeReplace" },
	Rx = { label = "REPLACE", short = "R", hl = "StlModeReplace" },
	Rv = { label = "REPLACE", short = "R", hl = "StlModeReplace" },
	Rvc = { label = "REPLACE", short = "R", hl = "StlModeReplace" },
	Rvx = { label = "REPLACE", short = "R", hl = "StlModeReplace" },

	c = { label = "COMMAND", short = "C", hl = "StlModeCommand" },
	cv = { label = "COMMAND", short = "C", hl = "StlModeCommand" },
	ce = { label = "COMMAND", short = "C", hl = "StlModeCommand" },
	r = { label = "PROMPT", short = "P", hl = "StlModeCommand" },
	rm = { label = "MORE", short = "M", hl = "StlModeCommand" },
	["r?"] = { label = "CONFIRM", short = "?", hl = "StlModeCommand" },
	["!"] = { label = "SHELL", short = "!", hl = "StlModeCommand" },

	t = { label = "TERMINAL", short = "T", hl = "StlModeTerminal" },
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
		return "StlFt"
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

	-- Base statusline groups (bg = NONE inherits terminal background)
	hl(0, "StatusLine", { bg = "NONE", fg = p.subtext0 })
	hl(0, "StatusLineNC", { bg = "NONE", fg = p.overlay0 })
	hl(0, "StlFill", { bg = "NONE" })
	hl(0, "StlDiv", { fg = p.overlay0, bg = "NONE" })

	-- Mode indicators
	hl(0, "StlModeNormal", { fg = p.blue, bg = "NONE", bold = true })
	hl(0, "StlModeInsert", { fg = p.green, bg = "NONE", bold = true })
	hl(0, "StlModeVisual", { fg = p.mauve, bg = "NONE", bold = true })
	hl(0, "StlModeReplace", { fg = p.red, bg = "NONE", bold = true })
	hl(0, "StlModeCommand", { fg = p.yellow, bg = "NONE", bold = true })
	hl(0, "StlModeTerminal", { fg = p.teal, bg = "NONE", bold = true })

	-- Active states (recording, search, visual selection, toggles)
	hl(0, "StlRec", { fg = p.red, bg = "NONE", bold = true })
	hl(0, "StlSearch", { fg = p.peach, bg = "NONE", bold = true })
	hl(0, "StlSelection", { fg = p.mauve, bg = "NONE", bold = true })
	hl(0, "StlInlay", { fg = p.sky, bg = "NONE", bold = true })
	hl(0, "StlFmt", { fg = p.peach, bg = "NONE", bold = true })

	-- Git status
	hl(0, "StlGitBranch", { fg = p.mauve, bg = "NONE", bold = true })
	hl(0, "StlGitAdd", { fg = p.green, bg = "NONE" })
	hl(0, "StlGitMod", { fg = p.yellow, bg = "NONE" })
	hl(0, "StlGitDel", { fg = p.red, bg = "NONE" })

	-- File & Diagnostics
	hl(0, "StlFile", { fg = p.text, bg = "NONE", bold = true })
	hl(0, "StlFileSpecial", { fg = p.subtext0, bg = "NONE", bold = true })
	hl(0, "StlFileMod", { fg = p.yellow, bg = "NONE", bold = true })
	hl(0, "StlFileRo", { fg = p.red, bg = "NONE" })

	hl(0, "StlDiagErr", { fg = p.red, bg = "NONE", bold = true })
	hl(0, "StlDiagWarn", { fg = p.yellow, bg = "NONE" })
	hl(0, "StlDiagInfo", { fg = p.sky, bg = "NONE" })
	hl(0, "StlDiagHint", { fg = p.teal, bg = "NONE" })

	-- Right metadata and position
	hl(0, "StlLsp", { fg = p.teal, bg = "NONE" })
	hl(0, "StlFt", { fg = p.blue, bg = "NONE" })
	hl(0, "StlIndent", { fg = p.subtext0, bg = "NONE" })
	hl(0, "StlMeta", { fg = p.overlay0, bg = "NONE" })
	hl(0, "StlMetaWarn", { fg = p.peach, bg = "NONE", bold = true })
	hl(0, "StlPos", { fg = p.text, bg = "NONE", bold = true })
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

local function git_segment()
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

local function file_segment()
	local ft = vim.bo.filetype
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

	local parts = { "%#StlFile#" .. escape_stl(display) }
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

local function filetype_segment(ft)
	if ft == "" then
		return nil
	end
	local devicons = get_devicons()
	if devicons then
		local icon, color = devicons.get_icon_color_by_filetype(ft, { default = false })
		if not icon then
			local path = vim.api.nvim_buf_get_name(0)
			if path ~= "" then
				icon, color = devicons.get_icon_color(
					vim.fn.fnamemodify(path, ":t"),
					vim.fn.fnamemodify(path, ":e"),
					{ default = false }
				)
			end
		end
		if icon and icon ~= "" then
			local ihl = get_ft_icon_hl(color)
			return "%#" .. ihl .. "#" .. icon .. " %#StlFt#" .. escape_stl(ft)
		end
	end
	return "%#StlFt#" .. escape_stl(ft)
end

local function indent_segment()
	if vim.o.columns < 95 then
		return nil
	end
	local sw = vim.bo.shiftwidth > 0 and vim.bo.shiftwidth or vim.bo.tabstop
	local label = vim.bo.expandtab and tostring(sw) or ("T" .. sw)
	return "%#StlIndent#󰌒 " .. label
end

local function encoding_segment()
	local enc = (vim.bo.fileencoding ~= "" and vim.bo.fileencoding or vim.o.encoding):upper()
	local ff_map = { unix = "LF", dos = "CRLF", mac = "CR" }
	local ff = ff_map[vim.bo.fileformat] or vim.bo.fileformat:upper()
	local non_default = (enc ~= "UTF-8") or (ff ~= "LF")

	if non_default then
		return "%#StlMetaWarn#" .. enc .. " " .. ff
	elseif vim.o.columns >= 115 then
		return "%#StlMeta#" .. enc .. " " .. ff
	end
	return nil
end

local function inlay_hints_enabled()
	if not vim.lsp.inlay_hint then
		return false
	end
	local ok, enabled = pcall(vim.lsp.inlay_hint.is_enabled, { bufnr = 0 })
	return ok and enabled == true
end

local function position_segment()
	local cur_line = vim.fn.line(".")
	local cur_col = vim.fn.col(".")
	if vim.o.columns < 80 then
		return "%#StlPos#" .. cur_line .. ":" .. cur_col .. " "
	end
	return "%#StlMeta#Ln %#StlPos#" .. cur_line .. "%#StlMeta#, Col %#StlPos#" .. cur_col .. " "
end

function M.render()
	local ft = vim.bo.filetype
	if EXCLUDED_FT[ft] then
		return "%#StlFill#"
	end

	local div = " %#StlDiv#· "
	local m_code = vim.api.nvim_get_mode().mode
	local mode = MODE_MAP[m_code] or MODE_MAP[m_code:sub(1, 1)] or MODE_MAP.n
	local mode_label = vim.o.columns < 80 and mode.short or mode.label

	-- Left: ◆ NORMAL ·  main +3 ~1 · lua/config/statusline.lua ●   1  2
	local left_head = "%#StlFill# %#" .. mode.hl .. "#◆ " .. mode_label
	local rec = vim.fn.reg_recording()
	if rec ~= "" then
		left_head = left_head .. "  %#StlRec#󰑋 @" .. escape_stl(rec)
	end

	local left_parts = { left_head }
	local git = git_segment()
	if git then
		table.insert(left_parts, git)
	end

	local buf_part = file_segment()
	local diag = diag_segment()
	if diag then
		buf_part = buf_part .. "  " .. diag
	end
	table.insert(left_parts, buf_part)

	-- Right:  3/14 · 󰒆 12L · 󰅴 IH · 󰉼 FMT · 󰒋 lua_ls ·  lua · 󰌒 4 · UTF-8 LF · 72% · 48/253:12
	local right_parts = {}
	local is_special = SPECIAL_FT[ft] ~= nil or vim.bo.buftype ~= ""

	local search = search_segment()
	if search then
		table.insert(right_parts, search)
	end

	local sel = selection_segment(m_code)
	if sel then
		table.insert(right_parts, sel)
	end

	if not is_special then
		if inlay_hints_enabled() then
			table.insert(right_parts, "%#StlInlay#󰅴 IH")
		end

		if vim.g.autoformat == true then
			table.insert(right_parts, "%#StlFmt#󰉼 FMT")
		end

		if vim.o.columns >= 80 then
			local clients = vim.lsp.get_clients({ bufnr = 0 })
			if #clients > 0 then
				local seen, names = {}, {}
				for _, c in ipairs(clients) do
					if not seen[c.name] then
						seen[c.name] = true
						table.insert(names, c.name)
					end
				end
				table.insert(right_parts, "%#StlLsp#󰒋 " .. escape_stl(table.concat(names, ",")))
			end
		end

		local ft_seg = filetype_segment(ft)
		if ft_seg then
			table.insert(right_parts, ft_seg)
		end

		local indent_seg = indent_segment()
		if indent_seg then
			table.insert(right_parts, indent_seg)
		end

		local enc_seg = encoding_segment()
		if enc_seg then
			table.insert(right_parts, enc_seg)
		end
	end

	table.insert(right_parts, position_segment())

	return table.concat(left_parts, div) .. "%#StlFill#%<%=" .. table.concat(right_parts, div)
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
