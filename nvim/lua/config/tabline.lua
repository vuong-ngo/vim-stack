-- ================================================
-- Script: tabline.lua
-- Description: Zero-plugin minimal Graphite native buffer tabline (transparent, typographic, mouse click + <leader>1..9 jump).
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

local function apply_highlights()
	local hl = vim.api.nvim_set_hl
	-- Catppuccin Mocha (100% transparent bg=NONE, sleek underline active tab)
	hl(0, "TabLineFill", { bg = "NONE" })
	hl(0, "TabLine", { bg = "NONE", fg = "#6c7086" })
	hl(0, "TabLineSel", { bg = "NONE", fg = "#cdd6f4", bold = true, underline = true })
	hl(0, "TabLineIdxSel", { bg = "NONE", fg = "#89b4fa", bold = true, underline = true })
	hl(0, "TabLineIdx", { bg = "NONE", fg = "#585b70" })
	hl(0, "TabLineMod", { bg = "NONE", fg = "#fab387", bold = true })
	hl(0, "TabLineModSel", { bg = "NONE", fg = "#f9e2af", bold = true, underline = true })
	hl(0, "TabLineErr", { bg = "NONE", fg = "#f38ba8", bold = true })
	hl(0, "TabLineErrSel", { bg = "NONE", fg = "#f38ba8", bold = true, underline = true })
	hl(0, "TabLineWarn", { bg = "NONE", fg = "#f9e2af" })
	hl(0, "TabLineWarnSel", { bg = "NONE", fg = "#f9e2af", bold = true, underline = true })
	hl(0, "TabLineTab", { bg = "NONE", fg = "#cba6f7", bold = true })
	hl(0, "TabLineTrunc", { bg = "NONE", fg = "#89b4fa" })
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
	local errs = #vim.diagnostic.get(bufnr, { severity = vim.diagnostic.severity.ERROR })
	local warns = #vim.diagnostic.get(bufnr, { severity = vim.diagnostic.severity.WARN })
	return errs, warns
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

	for idx, b in ipairs(bufs) do
		local is_cur = (b == cur)
		if is_cur then
			cur_pos = idx
		end

		local raw_name = names[b]
		local safe_name = escape_stl(raw_name)
		local is_mod = vim.bo[b].modified
		local errs, warns = get_diag_counts(b)

		local parts = { "%" .. b .. "@v:lua.NativeTablineClick@" }
		local width = 0

		if is_cur then
			table.insert(parts, "%#TabLineIdxSel#" .. idx .. " ")
		else
			table.insert(parts, "%#TabLineIdx#" .. idx .. " ")
		end
		width = width + 1 + #tostring(idx)

		local text_hl = is_cur and "%#TabLineSel#" or "%#TabLine#"
		table.insert(parts, text_hl .. safe_name)
		width = width + vim.fn.strdisplaywidth(raw_name)

		if is_mod then
			local mod_hl = is_cur and "%#TabLineModSel#" or "%#TabLineMod#"
			table.insert(parts, mod_hl .. " o")
			width = width + 2
		end

		if errs > 0 then
			local err_hl = is_cur and "%#TabLineErrSel#" or "%#TabLineErr#"
			table.insert(parts, err_hl .. " E" .. errs)
			width = width + 2 + #tostring(errs)
		elseif warns > 0 then
			local warn_hl = is_cur and "%#TabLineWarnSel#" or "%#TabLineWarn#"
			table.insert(parts, warn_hl .. " W" .. warns)
			width = width + 2 + #tostring(warns)
		end

		table.insert(parts, "%#TabLineFill#   %X")
		width = width + 3

		table.insert(items, { text = table.concat(parts), width = width })
	end

	-- Right-side real Vim tab indicator (only when >1 tabpage open)
	local tab_count = vim.fn.tabpagenr("$")
	local right = ""
	local right_width = 0
	if tab_count > 1 then
		local label = "tab " .. vim.fn.tabpagenr() .. "/" .. tab_count .. " "
		right = "%#TabLineTab#" .. label
		right_width = #label
	end

	-- Fit visible window around active buffer so it never gets cut off
	local max_width = math.max(20, vim.o.columns - right_width - 4)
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

	local out = { " " }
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

function _G.NativeTabline()
	return M.render()
end

function M.goto_index(idx)
	local bufs = get_valid_buffers()
	local target = bufs[idx]
	if target and vim.api.nvim_buf_is_valid(target) then
		vim.api.nvim_set_current_buf(target)
	end
end

function M.setup()
	apply_highlights()
	vim.opt.showtabline = 2
	vim.opt.tabline = "%!v:lua.NativeTabline()"

	local group = vim.api.nvim_create_augroup("NativeBufferTabline", { clear = true })

	-- Re-apply vibrant highlights whenever colorscheme reloads
	vim.api.nvim_create_autocmd("ColorScheme", {
		group = group,
		callback = apply_highlights,
	})

	-- Hide tabline cleanly on Snacks Dashboard; show it on normal buffers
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

	-- Refresh tabline when diagnostics change so error/warn counts stay live
	vim.api.nvim_create_autocmd("DiagnosticChanged", {
		group = group,
		callback = function()
			vim.cmd.redrawtabline()
		end,
	})
end

return M
