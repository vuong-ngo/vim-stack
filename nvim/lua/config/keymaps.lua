-- ================================================
-- Script: keymaps.lua
-- Description: Essential keymaps for Neovim (pure Vim motions preserved; special plugins mapped cleanly under <leader> and Ctrl).
-- ================================================

local set = vim.keymap.set

local function map(mode, lhs, rhs, desc)
	set(mode, lhs, rhs, { desc = desc, noremap = true, silent = true })
end

-- Clear Search Highlights (<esc>)
map("n", "<esc>", "<cmd>nohlsearch<CR>", "Clear Search Highlight")

-- Buffer Switching (H / L)
map("n", "H", function()
	if not pcall(vim.cmd, "BufferLineCyclePrev") then
		vim.cmd("bprevious")
	end
end, "Previous Buffer")
map("n", "L", function()
	if not pcall(vim.cmd, "BufferLineCycleNext") then
		vim.cmd("bnext")
	end
end, "Next Buffer")

-- Smart Buffer Delete (:bd / :bd! / <leader>bd -> Snacks.bufdelete, preserves split layout)
vim.api.nvim_create_user_command("Bd", function(cmd)
	if Snacks and Snacks.bufdelete then
		Snacks.bufdelete({ force = cmd.bang })
	else
		vim.cmd(cmd.bang and "bdelete!" or "bdelete")
	end
end, { bang = true, desc = "Delete Buffer (Preserve Window Layout)" })

vim.keymap.set("ca", "bd", function()
	return (vim.fn.getcmdtype() == ":" and vim.fn.getcmdline() == "bd") and "Bd" or "bd"
end, { expr = true })

map("n", "<leader>bd", "<cmd>Bd<CR>", "Delete Buffer")

-- Keep Visual Selection when Indenting / Outdenting
map("x", "<", "<gv", "Outdent Selection")
map("x", ">", ">gv", "Indent Selection")

-- Move Lines / Selected Blocks Up & Down (Alt + j/k)
map("n", "<A-j>", "<cmd>execute 'move .+' . v:count1<cr>==", "Move Line Down")
map("n", "<A-k>", "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==", "Move Line Up")
map("x", "<A-j>", ":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv", "Move Selection Down")
map("x", "<A-k>", ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv", "Move Selection Up")

-- ------------------------------------------------------------
-- 1. FILE EXPLORER & QUICK SEARCH (SPECIAL UTILITIES)
-- ------------------------------------------------------------
-- Toggle Sidebar Explorer (<leader>e)
map("n", "<leader>e", function()
	Snacks.explorer({ hidden = true, ignored = true })
end, "Toggle Sidebar Explorer")

-- Quick File Search (Ctrl+P or <leader>ff)
map("n", "<C-p>", function()
	Snacks.picker.files({ hidden = true })
end, "Find Files (Ctrl+P)")

map("n", "<leader>ff", function()
	Snacks.picker.files({ hidden = true })
end, "Find Files")

-- Live Grep / Project Text Search (<leader>fg)
local function safe_grep()
	if vim.fn.executable("rg") == 1 then
		Snacks.picker.grep()
	else
		vim.notify(
			"ripgrep ('rg') is not installed. Run 'sudo pacman -S ripgrep' or ./install-deps.sh to enable live grep.",
			vim.log.levels.WARN,
			{ title = "ripgrep Missing" }
		)
	end
end
map("n", "<leader>fg", safe_grep, "Search Text (Grep)")

-- Recent Files (<leader>fr)
map("n", "<leader>fr", function()
	Snacks.picker.recent()
end, "Recent Files")

-- Open Buffers List (<leader>fb)
map("n", "<leader>fb", function()
	Snacks.picker.buffers()
end, "Open Buffers")

-- ------------------------------------------------------------
-- 2. INTEGRATED TERMINAL
-- ------------------------------------------------------------
-- Note: Snacks.terminal natively provides double-<Esc> (term_normal) to exit
-- Terminal Mode without adding a global timeoutlen delay to single <Esc> presses.

-- Toggle Floating Terminal (Ctrl+/, <C-_> fallback)
map({ "n", "t" }, "<C-/>", function()
	Snacks.terminal()
end, "Toggle Integrated Terminal")
map({ "n", "t" }, "<C-_>", function()
	Snacks.terminal()
end, "which_key_ignore")

-- ------------------------------------------------------------
-- 3. LSP, DIAGNOSTICS & FORMATTING
-- ------------------------------------------------------------
-- Remove Neovim 0.11+/0.12 default gr* LSP prefix mappings so `gr` fires immediately
for _, lhs in ipairs({ "grn", "gra", "grr", "gri", "grt", "grx" }) do
	pcall(vim.keymap.del, "n", lhs)
end
pcall(vim.keymap.del, "x", "gra")

map("n", "gd", function()
	vim.lsp.buf.definition()
end, "Goto Definition")
map("n", "gr", function()
	Snacks.picker.lsp_references()
end, "Find References")
map("n", "gI", function()
	vim.lsp.buf.implementation()
end, "Goto Implementation")
map("n", "K", function()
	vim.lsp.buf.hover()
end, "Hover Documentation")
map({ "n", "x" }, "<leader>ca", function()
	vim.lsp.buf.code_action()
end, "Code Action")
map("n", "<leader>rn", function()
	vim.lsp.buf.rename()
end, "Rename Symbol")

local function format_document()
	local ok, conform = pcall(require, "conform")
	if ok then
		conform.format({ async = true, lsp_format = "fallback" })
	else
		vim.lsp.buf.format({ async = true })
	end
end

map({ "n", "v" }, "<leader>cf", format_document, "Format Document")

-- ------------------------------------------------------------
-- 4. DIAGNOSTICS & SYMBOLS
-- ------------------------------------------------------------
-- Workspace Diagnostics (<leader>xx)
map("n", "<leader>xx", function()
	Snacks.picker.diagnostics()
end, "Workspace Diagnostics")

-- Current Buffer Diagnostics (<leader>xd)
map("n", "<leader>xd", function()
	Snacks.picker.diagnostics_buffer()
end, "Buffer Diagnostics")

-- Line Diagnostics Float (<leader>xl)
map("n", "<leader>xl", function()
	vim.diagnostic.open_float({ border = "rounded" })
end, "Line Diagnostic Details")

-- Jump directly to previous / next Error ([e / ]e)
local function jump_error(count)
	vim.diagnostic.jump({ count = count, severity = vim.diagnostic.severity.ERROR })
end

map("n", "[e", function()
	jump_error(-1)
end, "Previous Error")
map("n", "]e", function()
	jump_error(1)
end, "Next Error")

-- Document Symbols / Outline (<leader>ss)
map("n", "<leader>ss", function()
	Snacks.picker.lsp_symbols()
end, "Document Symbols (Outline)")

-- Workspace Symbols (<leader>sS)
map("n", "<leader>sS", function()
	Snacks.picker.lsp_workspace_symbols()
end, "Workspace Symbols")

-- Toggle LSP Inlay Hints (<leader>uh)
map("n", "<leader>uh", function()
	if vim.lsp.inlay_hint then
		local enabled = vim.lsp.inlay_hint.is_enabled()
		vim.lsp.inlay_hint.enable(not enabled)
		vim.notify(
			"LSP Inlay Hints: " .. (not enabled and "ON" or "OFF"),
			vim.log.levels.INFO,
			{ title = "LSP" }
		)
	else
		vim.notify("Inlay hints not supported in this Neovim version", vim.log.levels.WARN)
	end
end, "Toggle Inlay Hints")

-- Toggle Line Wrap (<leader>uw)
map("n", "<leader>uw", function()
	vim.wo.wrap = not vim.wo.wrap
	vim.notify("Line Wrap: " .. (vim.wo.wrap and "ON" or "OFF"), vim.log.levels.INFO, { title = "UI" })
end, "Toggle Line Wrap")

-- ------------------------------------------------------------
-- 5. QUICKFIX LIST
-- ------------------------------------------------------------
map("n", "[q", "<cmd>cprev<CR>", "Previous Quickfix Item")
map("n", "]q", "<cmd>cnext<CR>", "Next Quickfix Item")
map("n", "<leader>qo", "<cmd>copen<CR>", "Open Quickfix List")
map("n", "<leader>qc", "<cmd>cclose<CR>", "Close Quickfix List")


