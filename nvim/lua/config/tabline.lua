-- ================================================
-- File: tabline.lua
-- Native buffer tabline: workspace root, numbered buffers, devicons, diagnostics, click handlers, and <leader>1..9 jump.
-- ================================================

local M = {}

local EXCLUDED_FT = {
	snacks_dashboard = true,
	snacks_picker_list = true,
	snacks_picker_input = true,
	snacks_picker_preview = true,
	snacks_layout_box = true,
	snacks_terminal = true,
	snacks_notif_history = true,
	qf = true,
	help = true,
	man = true,
	checkhealth = true,
	netrw = true,
}

local FALLBACK_PALETTE = {
	surface1 = "#45475a",
	surface2 = "#585b70",
	overlay0 = "#6c7086",
	subtext0 = "#a6adc8",
	text = "#cdd6f4",
	sapphire = "#74c7ec",
	lavender = "#b4befe",
	teal = "#94e2d5",
	blue = "#89b4fa",
	yellow = "#f9e2af",
	peach = "#fab387",
	red = "#f38ba8",
	mauve = "#cba6f7",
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

local icon_hl_cache = {}
local devicons_mod = false

local function get_devicons()
	if devicons_mod == false then
		local ok, mod = pcall(require, "nvim-web-devicons")
		devicons_mod = ok and mod or nil
	end
	return devicons_mod
end

local function get_active_icon_hl(color)
	if not color or color == "" then
		return "TabLineIdxSel"
	end
	local key = color:gsub("#", "")
	if not icon_hl_cache[key] then
		local group = "TabLineIconSel_" .. key
		vim.api.nvim_set_hl(0, group, { bg = "NONE", fg = color })
		icon_hl_cache[key] = group
	end
	return icon_hl_cache[key]
end

local function apply_highlights()
	local hl = vim.api.nvim_set_hl
	local p = get_palette()
	local sapphire = p.sapphire or FALLBACK_PALETTE.sapphire
	local lavender = p.lavender or FALLBACK_PALETTE.lavender
	local teal = p.teal or FALLBACK_PALETTE.teal
	icon_hl_cache = {}

	-- Base tabline groups (bg = NONE inherits terminal background)
	hl(0, "TabLineFill", { bg = "NONE" })
	hl(0, "TabLineAccent", { bg = "NONE", fg = sapphire, bold = true })
	hl(0, "TabLineDiv", { bg = "NONE", fg = p.surface2 })
	hl(0, "TabLineProject", { bg = "NONE", fg = teal, bold = true })
	hl(0, "TabLineProjectName", { bg = "NONE", fg = lavender, bold = true })
	hl(0, "TabLineTrunc", { bg = "NONE", fg = sapphire, bold = true })
	hl(0, "TabLineTab", { bg = "NONE", fg = p.mauve, bold = true })
	hl(0, "TabLineCount", { bg = "NONE", fg = sapphire, bold = true })
	hl(0, "TabLineModCount", { bg = "NONE", fg = p.peach, bold = true })

	-- Active buffer
	hl(0, "TabLineIdxSel", { bg = "NONE", fg = sapphire, bold = true })
	hl(0, "TabLineSel", { bg = "NONE", fg = p.text, bold = true })
	hl(0, "TabLineModSel", { bg = "NONE", fg = p.peach, bold = true })
	hl(0, "TabLineRoSel", { bg = "NONE", fg = p.red })
	hl(0, "TabLineErrSel", { bg = "NONE", fg = p.red, bold = true })
	hl(0, "TabLineWarnSel", { bg = "NONE", fg = p.yellow, bold = true })

	-- Inactive buffer
	hl(0, "TabLineIdx", { bg = "NONE", fg = p.surface2 })
	hl(0, "TabLineIcon", { bg = "NONE", fg = p.overlay0 })
	hl(0, "TabLine", { bg = "NONE", fg = p.overlay0 })
	hl(0, "TabLineMod", { bg = "NONE", fg = p.peach })
	hl(0, "TabLineRo", { bg = "NONE", fg = p.red })
	hl(0, "TabLineErr", { bg = "NONE", fg = p.red })
	hl(0, "TabLineWarn", { bg = "NONE", fg = p.yellow })
end

local function get_valid_buffers()
	local bufs = {}
	for _, b in ipairs(vim.api.nvim_list_bufs()) do
		if vim.api.nvim_buf_is_valid(b) and vim.bo[b].buflisted then
			local bt = vim.bo[b].buftype
			local ft = vim.bo[b].filetype
			local name = vim.api.nvim_buf_get_name(b)
			if bt == "" and not EXCLUDED_FT[ft] and (name == "" or vim.fn.isdirectory(name) == 0) then
				table.insert(bufs, b)
			end
		end
	end
	return bufs
end

local function escape_stl(s)
	return (s:gsub("%%", "%%%%"))
end

local function get_display_names(bufs)
	local counts = {}
	local bases = {}
	for _, b in ipairs(bufs) do
		local path = vim.api.nvim_buf_get_name(b)
		local base = path ~= "" and vim.fn.fnamemodify(path, ":t") or "[No Name]"
		bases[b] = base
		counts[base] = (counts[base] or 0) + 1
	end

	local names = {}
	for _, b in ipairs(bufs) do
		local base = bases[b]
		if counts[base] > 1 and base ~= "[No Name]" then
			local parent = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(b), ":h:t")
			names[b] = parent ~= "" and (parent .. "/" .. base) or base
		else
			names[b] = base
		end
	end
	return names
end

local function get_diag_counts(bufnr)
	local counts = vim.diagnostic.count(bufnr)
	return counts[vim.diagnostic.severity.ERROR] or 0, counts[vim.diagnostic.severity.WARN] or 0
end

local function get_file_icon(bufnr)
	local devicons = get_devicons()
	if not devicons then
		return nil, nil
	end
	local path = vim.api.nvim_buf_get_name(bufnr)
	if path == "" then
		return nil, nil
	end
	local fname = vim.fn.fnamemodify(path, ":t")
	local ext = vim.fn.fnamemodify(path, ":e")
	local icon, color = devicons.get_icon_color(fname, ext, { default = true })
	if not icon or icon == "" then
		return nil, nil
	end
	return icon, color
end

-- Mouse click handler: Left click switches buffer, Middle click closes buffer
function _G.NativeTablineClick(bufnr, _, button)
	if not vim.api.nvim_buf_is_valid(bufnr) then
		return
	end
	if button == "l" then
		vim.api.nvim_set_current_buf(bufnr)
	elseif button == "m" then
		if Snacks and Snacks.bufdelete then
			Snacks.bufdelete({ buf = bufnr })
		else
			pcall(vim.api.nvim_buf_delete, bufnr, {})
		end
	end
end

function M.render()
	local bufs = get_valid_buffers()
	if #bufs == 0 then
		return "%#TabLineFill#"
	end

	local cur = vim.api.nvim_get_current_buf()
	local names = get_display_names(bufs)

	local items = {}
	local cur_pos = 1
	local mod_count = 0
	local total_errs = 0
	local total_warns = 0

	for idx, b in ipairs(bufs) do
		local is_cur = (b == cur)
		if is_cur then
			cur_pos = idx
		end

		local raw_name = names[b]
		local safe_name = escape_stl(raw_name)
		local icon, icon_color = get_file_icon(b)
		local is_mod = vim.bo[b].modified
		local is_ro = vim.bo[b].readonly or not vim.bo[b].modifiable
		local errs, warns = get_diag_counts(b)

		if is_mod then
			mod_count = mod_count + 1
		end
		total_errs = total_errs + errs
		total_warns = total_warns + warns

		local parts = { "%" .. b .. "@v:lua.NativeTablineClick@" }
		local plain = {}

		if is_cur then
			table.insert(parts, "%#TabLineIdxSel#" .. idx .. " ")
			table.insert(plain, idx .. " ")
			if icon then
				local ihl = get_active_icon_hl(icon_color)
				table.insert(parts, "%#" .. ihl .. "#" .. icon .. " ")
				table.insert(plain, icon .. " ")
			end
			table.insert(parts, "%#TabLineSel#" .. safe_name)
			table.insert(plain, raw_name)
		else
			table.insert(parts, "%#TabLineIdx#" .. idx .. " ")
			table.insert(plain, idx .. " ")
			if icon then
				table.insert(parts, "%#TabLineIcon#" .. icon .. " ")
				table.insert(plain, icon .. " ")
			end
			table.insert(parts, "%#TabLine#" .. safe_name)
			table.insert(plain, raw_name)
		end

		if is_mod then
			local hl = is_cur and "%#TabLineModSel#" or "%#TabLineMod#"
			table.insert(parts, hl .. " ●")
			table.insert(plain, " ●")
		end

		if is_ro then
			local hl = is_cur and "%#TabLineRoSel#" or "%#TabLineRo#"
			table.insert(parts, hl .. " 󰌾")
			table.insert(plain, " 󰌾")
		end

		if errs > 0 then
			local hl = is_cur and "%#TabLineErrSel#" or "%#TabLineErr#"
			table.insert(parts, hl .. "  " .. errs)
			table.insert(plain, "  " .. errs)
		end
		if warns > 0 then
			local hl = is_cur and "%#TabLineWarnSel#" or "%#TabLineWarn#"
			table.insert(parts, hl .. "  " .. warns)
			table.insert(plain, "  " .. warns)
		end

		table.insert(parts, "%#TabLineFill#  %X")
		table.insert(plain, "  ")

		local width = vim.fn.strdisplaywidth(table.concat(plain))
		table.insert(items, { text = table.concat(parts), width = width })
	end

	-- Left-side accent bar + workspace root (on windows >= 90 cols)
	local left_prefix = "%#TabLineAccent#▍ %#TabLineFill#"
	local left_width = 2
	if vim.o.columns >= 90 then
		local cwd_name = vim.fn.fnamemodify(vim.fn.getcwd(), ":t")
		if cwd_name ~= "" then
			local p_plain = "▍ 󰉋 " .. cwd_name .. " │ "
			left_prefix = "%#TabLineAccent#▍ %#TabLineProject#󰉋 %#TabLineProjectName#"
				.. escape_stl(cwd_name)
				.. " %#TabLineDiv#│ %#TabLineFill#"
			left_width = vim.fn.strdisplaywidth(p_plain)
		end
	end

	-- Right-side summary: unsaved count · workspace diagnostics · tabpages · buffer counter
	local div = " %#TabLineDiv#· "
	local right_parts = {}
	local right_plain_parts = {}

	if mod_count > 0 and #bufs > 1 then
		table.insert(right_parts, "%#TabLineModCount#● " .. mod_count)
		table.insert(right_plain_parts, "● " .. mod_count)
	end

	if #bufs > 1 and (total_errs > 0 or total_warns > 0) then
		local d_parts, d_plain = {}, {}
		if total_errs > 0 then
			table.insert(d_parts, "%#TabLineErrSel# " .. total_errs)
			table.insert(d_plain, " " .. total_errs)
		end
		if total_warns > 0 then
			table.insert(d_parts, "%#TabLineWarnSel# " .. total_warns)
			table.insert(d_plain, " " .. total_warns)
		end
		table.insert(right_parts, table.concat(d_parts, " "))
		table.insert(right_plain_parts, table.concat(d_plain, " "))
	end

	local tab_count = vim.fn.tabpagenr("$")
	if tab_count > 1 then
		local t_label = "󰓩 " .. vim.fn.tabpagenr() .. "/" .. tab_count
		table.insert(right_parts, "%#TabLineTab#" .. t_label)
		table.insert(right_plain_parts, t_label)
	end

	local b_label = cur_pos .. "/" .. #bufs
	table.insert(right_parts, "%#TabLineCount#" .. b_label)
	table.insert(right_plain_parts, b_label)

	local right = table.concat(right_parts, div) .. " %#TabLineAccent#▐%#TabLineFill#"
	local right_width = vim.fn.strdisplaywidth(table.concat(right_plain_parts, " · ") .. " ▐")

	local max_width = math.max(20, vim.o.columns - left_width - right_width - 4)
	local start_i, end_i = cur_pos, cur_pos
	local total_w = items[cur_pos].width

	while true do
		local expanded = false
		if end_i < #items and total_w + items[end_i + 1].width <= max_width then
			end_i = end_i + 1
			total_w = total_w + items[end_i].width
			expanded = true
		end
		if start_i > 1 and total_w + items[start_i - 1].width <= max_width then
			start_i = start_i - 1
			total_w = total_w + items[start_i].width
			expanded = true
		end
		if not expanded then
			break
		end
	end

	local out = { left_prefix }
	if start_i > 1 then
		table.insert(out, "%#TabLineTrunc#‹ ")
	end
	for i = start_i, end_i do
		table.insert(out, items[i].text)
	end
	if end_i < #items then
		table.insert(out, "%#TabLineTrunc#›")
	end

	table.insert(out, "%#TabLineFill#%=" .. right)
	return table.concat(out)
end

-- Jump directly to buffer by 1-based visual index (<leader>1..9)
function M.goto_index(idx)
	local bufs = get_valid_buffers()
	if bufs[idx] then
		vim.api.nvim_set_current_buf(bufs[idx])
	end
end

function M.setup()
	apply_highlights()

	vim.opt.showtabline = 2
	vim.opt.tabline = "%!v:lua.NativeTabline()"

	_G.NativeTabline = M.render

	local group = vim.api.nvim_create_augroup("NativeTabline", { clear = true })

	vim.api.nvim_create_autocmd("ColorScheme", {
		group = group,
		callback = apply_highlights,
	})

	vim.api.nvim_create_autocmd({ "BufEnter", "FileType" }, {
		group = group,
		callback = function()
			if vim.bo.filetype == "snacks_dashboard" then
				vim.opt.showtabline = 0
			else
				vim.opt.showtabline = 2
			end
		end,
	})

	vim.api.nvim_create_autocmd({ "DiagnosticChanged", "DirChanged" }, {
		group = group,
		callback = function()
			vim.cmd.redrawtabline()
		end,
	})
end

return M
