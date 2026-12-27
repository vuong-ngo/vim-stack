-- ================================================
-- File: autocmds.lua
-- Autocommands for yank feedback, file reload, cursor restore, formatting, and utility windows.
-- ================================================

local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd

-- Flash yanked region for 150ms
autocmd("TextYankPost", {
	group = augroup("HighlightOnYank", { clear = true }),
	callback = function()
		(vim.hl or vim.highlight).on_yank({
			higroup = "Visual",
			timeout = 150,
		})
	end,
})

-- Check for external file changes on focus, buffer enter, or idle
local reload_group = augroup("AutoReloadOnFocus", { clear = true })
autocmd({ "FocusGained", "BufEnter", "CursorHold" }, {
	group = reload_group,
	pattern = "*",
	callback = function()
		if vim.bo.buftype == "" and vim.fn.getcmdwintype() == "" then
			vim.cmd("silent! checktime")
		end
	end,
})

-- Restore last cursor position when reopening a buffer
local restore_cursor_group = augroup("RestoreCursorPosition", { clear = true })
autocmd("BufReadPost", {
	group = restore_cursor_group,
	pattern = "*",
	callback = function(ev)
		local exclude = { "gitcommit", "gitrebase" }
		if vim.bo[ev.buf].buftype ~= "" or vim.tbl_contains(exclude, vim.bo[ev.buf].filetype) then
			return
		end
		local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
		local lcount = vim.api.nvim_buf_line_count(ev.buf)
		if mark[1] > 0 and mark[1] <= lcount then
			pcall(vim.api.nvim_win_set_cursor, 0, mark)
		end
	end,
})

-- Keep wrap on and spell off for prose and commit buffers
local no_spell_group = augroup("DisableSpellOnText", { clear = true })
autocmd("FileType", {
	group = no_spell_group,
	pattern = { "text", "plaintex", "typst", "gitcommit" },
	callback = function()
		vim.opt_local.wrap = true
		vim.opt_local.spell = false
	end,
})

-- Disable line wrapping on Markdown files (keeps wide tables intact)
autocmd("FileType", {
	group = augroup("DisableWrapOnMarkdown", { clear = true }),
	pattern = { "markdown", "markdown.mdx" },
	callback = function()
		vim.opt_local.wrap = false
		vim.opt_local.spell = false
	end,
})

-- Rebalance splits on terminal or window resize
autocmd("VimResized", {
	group = augroup("ResizeSplits", { clear = true }),
	callback = function()
		local current_tab = vim.fn.tabpagenr()
		vim.cmd("tabdo wincmd =")
		vim.cmd("tabnext " .. current_tab)
	end,
})

-- Auto-create missing parent directories when saving a new nested file
autocmd("BufWritePre", {
	group = augroup("AutoCreateDir", { clear = true }),
	callback = function(ev)
		if ev.match:match("^%w%w+:[\\/][\\/]") then
			return
		end
		local file = (vim.uv or vim.loop).fs_realpath(ev.match) or ev.match
		vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
	end,
})

-- Close auxiliary/readonly utility windows cleanly with 'q' (and '<Esc>' on notification popups)
local esc_close_ft = { notify = true, snacks_notif_history = true }
autocmd("FileType", {
	group = augroup("CloseWithQ", { clear = true }),
	pattern = { "help", "qf", "man", "checkhealth", "lspinfo", "notify", "snacks_notif_history" },
	callback = function(ev)
		vim.bo[ev.buf].buflisted = false
		local function close_win()
			if not pcall(vim.cmd, "close") then
				pcall(vim.api.nvim_buf_delete, ev.buf, { force = true })
			end
		end
		vim.keymap.set("n", "q", close_win, { buffer = ev.buf, silent = true, desc = "Close Window" })
		if esc_close_ft[vim.bo[ev.buf].filetype] then
			vim.keymap.set("n", "<Esc>", close_win, { buffer = ev.buf, silent = true, desc = "Close Window" })
		end
	end,
})

-- Prevent auto-inserting comment leader on newline with o / O
autocmd("FileType", {
	group = augroup("NoAutoCommentNewline", { clear = true }),
	callback = function()
		vim.opt_local.formatoptions:remove({ "r", "o" })
	end,
})
