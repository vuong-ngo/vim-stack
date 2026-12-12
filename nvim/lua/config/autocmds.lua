-- ================================================
-- Script: autocmds.lua
-- Description: This file contains autocommands for Neovim, including auto-reloading files changed outside Neovim, restoring the last cursor position, and globally disabling spell checking.
-- ================================================

-- Kept in sync with the "auto-reload changed files + restore cursor
-- position" feature in vimrc.

local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd

-- ---------- SUBTLE HIGHLIGHT ON YANK ----------
-- Briefly flashes copied text for subtle visual feedback (150ms).
autocmd("TextYankPost", {
	group = augroup("HighlightOnYank", { clear = true }),
	callback = function()
		(vim.hl or vim.highlight).on_yank({
			higroup = "Visual",
			timeout = 150,
		})
	end,
})

-- ---------- AUTO-RELOAD FILES CHANGED OUTSIDE NEOVIM ----------
-- vim.opt.autoread = true (set in config/options.lua) only reloads on
-- certain events by default; force a check whenever focus returns to
-- Neovim or you move to a different buffer, so external changes (git
-- checkout, another editor, a build script) are picked up immediately.
local reload_group = augroup("AutoReloadOnFocus", { clear = true })
autocmd({ "FocusGained", "BufEnter", "CursorHold" }, {
	group = reload_group,
	pattern = "*",
	callback = function()
		if vim.o.buftype ~= "nofile" and vim.fn.getcmdwintype() == "" then
			vim.cmd("silent! checktime")
		end
	end,
})

-- ---------- RESTORE LAST CURSOR POSITION ----------
-- Reopening a file jumps back to the line/column you were last editing,
-- instead of always starting at line 1.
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

-- ---------- GLOBALLY DISABLE SPELL CHECKING ----------
-- Keep spell checking off on prose/git buffers (removing red squiggle noise)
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

-- ---------- MAIN IDE ERGONOMICS ----------
-- Auto-balance splits whenever terminal / Tmux pane / Niri window is resized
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

-- Close auxiliary/readonly utility windows cleanly with 'q' or '<Esc>'
autocmd("FileType", {
	group = augroup("CloseWithQ", { clear = true }),
	pattern = { "help", "qf", "man", "checkhealth", "lspinfo", "notify", "snacks_notif_history" },
	callback = function(ev)
		vim.bo[ev.buf].buflisted = false
		for _, key in ipairs({ "q", "<Esc>" }) do
			vim.keymap.set("n", key, "<cmd>close<cr>", { buffer = ev.buf, silent = true, desc = "Close Window" })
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
