-- ================================================
-- File: keymaps.lua
-- Core keymaps organized around 5 <leader> groups:
--   <leader>f  Find & Symbols        <leader>g  Git & Diff
--   <leader>c  Code & LSP            <leader>x  Diagnostics & Quickfix
--   <leader>u  UI & Toggles (toggles registered via Snacks.toggle in editor.lua)
-- ================================================

local set = vim.keymap.set

local function map(mode, lhs, rhs, desc, extra)
	local opts = vim.tbl_extend("force", { desc = desc, noremap = true, silent = true }, extra or {})
	set(mode, lhs, rhs, opts)
end

-- ------------------------------------------------------------
-- 1. CORE EDITING, MOTION & BUFFERS
-- ------------------------------------------------------------
map("n", "<esc>", "<cmd>nohlsearch<CR>", "Clear Search Highlight")

-- Wrap-aware j/k (preserves count jumps like 10j)
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", "Down (Wrap-Aware)", { expr = true })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", "Up (Wrap-Aware)", { expr = true })

-- Centered search & half-page scroll
map("n", "n", "nzzzv", "Next Search Match (Centered)")
map("n", "N", "Nzzzv", "Previous Search Match (Centered)")
map("n", "<C-d>", "<C-d>zz", "Half-Page Down (Centered)")
map("n", "<C-u>", "<C-u>zz", "Half-Page Up (Centered)")

-- Paste over visual selection without overwriting yank register
map("x", "p", '"_dP', "Paste Without Yanking Replaced Text")

-- Keep Visual Selection when Indenting / Outdenting
map("x", "<", "<gv", "Outdent Selection")
map("x", ">", ">gv", "Indent Selection")

-- Move Lines / Selected Blocks Up & Down (Alt + j/k)
map("n", "<A-j>", "<cmd>execute 'move .+' . v:count1<cr>==", "Move Line Down")
map("n", "<A-k>", "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==", "Move Line Up")
map("x", "<A-j>", ":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv", "Move Selection Down")
map("x", "<A-k>", ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv", "Move Selection Up")

-- Jump Between LSP Word References (Snacks.words)
map("n", "]]", function()
	Snacks.words.jump(vim.v.count1, true)
end, "Next Word Reference")
map("n", "[[", function()
	Snacks.words.jump(-vim.v.count1, true)
end, "Previous Word Reference")

-- Buffer Switching (H / L and <leader>1..9 matching Native Tabline indices)
map("n", "H", "<cmd>bprevious<CR>", "Previous Buffer")
map("n", "L", "<cmd>bnext<CR>", "Next Buffer")
for i = 1, 9 do
	map("n", "<leader>" .. i, function()
		require("config.tabline").goto_index(i)
	end, i == 1 and "Jump to Buffer 1..9" or "which_key_ignore")
end

-- Smart Buffer Delete (:bd / :bd! / :bd <buf> / :bdo -> Snacks.bufdelete, preserves split layout)
vim.api.nvim_create_user_command("Bd", function(cmd)
	local target
	if cmd.args ~= "" then
		target = tonumber(cmd.args) or vim.fn.bufnr(cmd.args)
	end
	if Snacks and Snacks.bufdelete then
		Snacks.bufdelete({ buf = target, force = cmd.bang })
	else
		local arg = cmd.args ~= "" and (" " .. cmd.args) or ""
		vim.cmd((cmd.bang and "bdelete!" or "bdelete") .. arg)
	end
end, { bang = true, nargs = "?", complete = "buffer", desc = "Delete Buffer (Preserve Window Layout)" })

vim.api.nvim_create_user_command("Bdo", function(cmd)
	if Snacks and Snacks.bufdelete then
		Snacks.bufdelete.other({ force = cmd.bang })
	end
end, { bang = true, desc = "Delete Other Buffers" })

vim.keymap.set("ca", "bd", function()
	return (vim.fn.getcmdtype() == ":" and vim.fn.getcmdline() == "bd") and "Bd" or "bd"
end, { expr = true })

vim.keymap.set("ca", "bdo", function()
	return (vim.fn.getcmdtype() == ":" and vim.fn.getcmdline() == "bdo") and "Bdo" or "bdo"
end, { expr = true })

-- ------------------------------------------------------------
-- 2. EXPLORER & TERMINAL (SNACKS)
-- ------------------------------------------------------------
local function open_snacks_explorer(cmd)
	local opts = { hidden = true, ignored = true }
	if cmd.args and cmd.args ~= "" then
		opts.cwd = vim.fn.expand(cmd.args)
	end
	Snacks.explorer(opts)
end

for _, cmd_name in ipairs({ "Lexplore", "Lex", "Explore" }) do
	vim.api.nvim_create_user_command(cmd_name, open_snacks_explorer, {
		nargs = "?",
		complete = "dir",
		desc = "Toggle Snacks Sidebar Explorer",
	})
end

map("n", "<leader>e", "<cmd>Lex<CR>", "Toggle Explorer (:Lex)")

-- Toggle Terminal (Ctrl+/, <C-_> fallback; <Esc><Esc> exits terminal mode)
map({ "n", "t" }, "<C-/>", function()
	Snacks.terminal()
end, "Toggle Terminal")
map({ "n", "t" }, "<C-_>", function()
	Snacks.terminal()
end, "which_key_ignore")

-- ------------------------------------------------------------
-- 3. FIND & SYMBOLS (<leader>f, <leader><space>, <C-p>)
-- ------------------------------------------------------------
local function safe_grep(fn)
	if vim.fn.executable("rg") == 1 then
		fn()
	else
		vim.notify(
			"ripgrep ('rg') is not installed. Run 'sudo pacman -S ripgrep' or ./install-deps.sh to enable live grep.",
			vim.log.levels.WARN,
			{ title = "ripgrep Missing" }
		)
	end
end

map("n", "<leader><space>", function()
	Snacks.picker.smart()
end, "Smart Find Files")
map("n", "<C-p>", function()
	Snacks.picker.files({ hidden = true })
end, "Find Files (Ctrl+P)")
map("n", "<leader>ff", function()
	Snacks.picker.files({ hidden = true })
end, "Find Files")
map("n", "<leader>fg", function()
	safe_grep(function()
		Snacks.picker.grep()
	end)
end, "Live Grep")
map({ "n", "x" }, "<leader>fw", function()
	safe_grep(function()
		Snacks.picker.grep_word()
	end)
end, "Grep Word / Selection")
map("n", "<leader>f/", function()
	Snacks.picker.lines()
end, "Search Buffer Lines")
map("n", "<leader>fs", function()
	Snacks.picker.lsp_symbols()
end, "Document Symbols")
map("n", "<leader>fS", function()
	Snacks.picker.lsp_workspace_symbols()
end, "Workspace Symbols")
map("n", "<leader>fk", function()
	Snacks.picker.keymaps()
end, "Search Keymaps")

-- ------------------------------------------------------------
-- 4. GIT (<leader>g)
-- Note: Buffer-local hunk & file actions (ga, gA, gu, gr, gR, gp, gb, gd, ]h, [h, ih)
--       are attached by gitsigns.nvim in lua/plugins/editor.lua.
-- ------------------------------------------------------------
map("n", "<leader>gs", function()
	Snacks.picker.git_status()
end, "Git Status")
map("n", "<leader>gl", function()
	Snacks.picker.git_log()
end, "Git Log")
map("n", "<leader>gf", function()
	Snacks.picker.git_log_file()
end, "Git File History")
map("n", "<leader>gD", function()
	Snacks.picker.git_diff()
end, "Git Diff (Hunks)")
map("n", "<leader>gB", function()
	Snacks.picker.git_branches()
end, "Git Branches")

-- ------------------------------------------------------------
-- 5. CODE, LSP & FORMATTING (<leader>c & g*)
-- ------------------------------------------------------------
-- Remove Neovim 0.11+ default gr* LSP prefix mappings so `gr` fires immediately
for _, lhs in ipairs({ "grn", "gra", "grr", "gri", "grt", "grx" }) do
	pcall(vim.keymap.del, "n", lhs)
end
pcall(vim.keymap.del, "x", "gra")

map("n", "gd", function()
	Snacks.picker.lsp_definitions()
end, "Goto Definition")
map("n", "gr", function()
	Snacks.picker.lsp_references()
end, "Find References")
map("n", "gI", function()
	Snacks.picker.lsp_implementations()
end, "Goto Implementation")
map("n", "gy", function()
	Snacks.picker.lsp_type_definitions()
end, "Goto Type Definition")
map("n", "K", function()
	if #vim.lsp.get_clients({ bufnr = 0, method = "textDocument/hover" }) > 0 then
		vim.lsp.buf.hover()
	else
		vim.cmd("normal! K")
	end
end, "Hover Documentation / Keyword Help")

map({ "n", "x" }, "<leader>ca", function()
	vim.lsp.buf.code_action()
end, "Code Action")
map("n", "<leader>cr", function()
	vim.lsp.buf.rename()
end, "Rename Symbol")
map("n", "<leader>cR", function()
	Snacks.rename.rename_file()
end, "Rename File (LSP Imports)")

local function format_document()
	local ok, conform = pcall(require, "conform")
	if ok then
		conform.format({ async = true, lsp_format = "fallback" })
	else
		vim.lsp.buf.format({ async = true })
	end
end

map({ "n", "x" }, "<leader>cf", format_document, "Format Document")
map("n", "<leader>cL", "<cmd>checkhealth vim.lsp<CR>", "LSP Info / Health")

-- ------------------------------------------------------------
-- 6. DIAGNOSTICS & QUICKFIX (<leader>x & [ / ])
-- ------------------------------------------------------------
map("n", "<leader>xx", function()
	Snacks.picker.diagnostics()
end, "Workspace Diagnostics")
map("n", "<leader>xd", function()
	Snacks.picker.diagnostics_buffer()
end, "Buffer Diagnostics")
map("n", "<leader>xl", function()
	vim.diagnostic.open_float({ border = "rounded" })
end, "Line Diagnostics")
map("n", "<leader>xq", function()
	Snacks.picker.qflist()
end, "Quickfix List")

map("n", "[q", "<cmd>cprev<CR>", "Previous Quickfix Item")
map("n", "]q", "<cmd>cnext<CR>", "Next Quickfix Item")

local function jump_error(count)
	vim.diagnostic.jump({ count = count, severity = vim.diagnostic.severity.ERROR })
end

map("n", "[e", function()
	jump_error(-1)
end, "Previous Error")
map("n", "]e", function()
	jump_error(1)
end, "Next Error")

-- ------------------------------------------------------------
-- 7. NOTIFICATIONS & OVERVIEW (<leader>u)
-- Note: Essential toggles (<leader>uf/uh/ud/uw/ur/ug) are registered
--       via Snacks.toggle in lua/plugins/editor.lua.
-- ------------------------------------------------------------
vim.api.nvim_create_user_command("Dashboard", function()
	Snacks.dashboard.open()
end, { desc = "Open Neovim Overview Dashboard" })

map("n", "<leader>un", function()
	Snacks.picker.notifications()
end, "Notification History")
map("n", "<leader>uD", function()
	Snacks.dashboard.open()
end, "Open Overview Dashboard")
