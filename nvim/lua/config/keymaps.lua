-- ================================================
-- File: keymaps.lua
-- Core keymaps and user commands for buffers, explorer, pickers, terminal, LSP, diagnostics, and toggles.
-- ================================================

local set = vim.keymap.set

local function map(mode, lhs, rhs, desc)
    set(mode, lhs, rhs, { desc = desc, noremap = true, silent = true })
end

-- Clear Search Highlights (<esc>)
map("n", "<esc>", "<cmd>nohlsearch<CR>", "Clear Search Highlight")

-- Buffer Switching (H / L and <leader>1..9 matching Native Tabline indices)
map("n", "H", "<cmd>bprevious<CR>", "Previous Buffer")
map("n", "L", "<cmd>bnext<CR>", "Next Buffer")
for i = 1, 9 do
    map("n", "<leader>" .. i, function()
        require("config.tabline").goto_index(i)
    end, i == 1 and "Jump to Buffer 1..9" or "which_key_ignore")
end

-- Smart Buffer Delete (:bd / :bd! / :bdo -> Snacks.bufdelete, preserves split layout)
vim.api.nvim_create_user_command("Bd", function(cmd)
    if Snacks and Snacks.bufdelete then
        Snacks.bufdelete({ force = cmd.bang })
    else
        vim.cmd(cmd.bang and "bdelete!" or "bdelete")
    end
end, { bang = true, desc = "Delete Buffer (Preserve Window Layout)" })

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
-- Sidebar Explorer via Vim-compatible Ex commands (:Lexplore / :Lex / :Explore -> Snacks.explorer)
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

map("n", "<leader>e", "<cmd>Lex<CR>", "Toggle Sidebar Explorer (:Lex)")

-- Smart Frecency Finder (<leader><space>: buffers + recent + files)
map("n", "<leader><space>", function()
    Snacks.picker.smart()
end, "Smart Find Files")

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

-- Open Buffers List (<leader>fb)
map("n", "<leader>fb", function()
    Snacks.picker.buffers()
end, "Open Buffers")

-- Search Word / Visual Selection Under Cursor (<leader>fw)
map({ "n", "x" }, "<leader>fw", function()
    Snacks.picker.grep_word()
end, "Search Word / Selection")

-- Document & Workspace Symbols (<leader>fs / <leader>fS)
map("n", "<leader>fs", function()
    Snacks.picker.lsp_symbols()
end, "Document Symbols (Outline)")
map("n", "<leader>fS", function()
    Snacks.picker.lsp_workspace_symbols()
end, "Workspace Symbols")

-- Help Tags, Keymaps, Marks, Registers, Undo History & Resume Last Picker
map("n", "<leader>fh", function()
    Snacks.picker.help()
end, "Help Pages")
map("n", "<leader>fk", function()
    Snacks.picker.keymaps()
end, "Search Keymaps")
map("n", "<leader>fm", function()
    Snacks.picker.marks()
end, "Marks")
map("n", '<leader>f"', function()
    Snacks.picker.registers()
end, "Registers (Yank History)")
map("n", "<leader>fu", function()
    Snacks.picker.undo()
end, "Undo History Tree")
map("n", "<leader>fR", function()
    Snacks.picker.resume()
end, "Resume Last Picker")

-- Git Pickers (<leader>gs / gl / gD / gB)
map("n", "<leader>gs", function()
    Snacks.picker.git_status()
end, "Git Status")
map("n", "<leader>gl", function()
    Snacks.picker.git_log()
end, "Git Log")
map("n", "<leader>gD", function()
    Snacks.picker.git_diff()
end, "Git Diff (Hunks)")
map("n", "<leader>gB", function()
    Snacks.picker.git_branches()
end, "Git Branches")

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
    vim.lsp.buf.hover()
end, "Hover Documentation")
map({ "n", "x" }, "<leader>ca", function()
    vim.lsp.buf.code_action()
end, "Code Action")
map("n", "<leader>cr", function()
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
map("n", "<leader>cL", "<cmd>checkhealth vim.lsp<CR>", "LSP Info / Health")

-- ------------------------------------------------------------
-- 4. DIAGNOSTICS, QUICKFIX & UI TOGGLES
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

-- Quickfix Navigation ([q / ]q; open/close via :copen / :cclose)
map("n", "[q", "<cmd>cprev<CR>", "Previous Quickfix Item")
map("n", "]q", "<cmd>cnext<CR>", "Next Quickfix Item")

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

-- Toggle LSP Inlay Hints (<leader>uh)
map("n", "<leader>uh", function()
    if vim.lsp.inlay_hint then
        local enabled = vim.lsp.inlay_hint.is_enabled()
        vim.lsp.inlay_hint.enable(not enabled)
        vim.cmd.redrawstatus()
        vim.notify(
            "LSP Inlay Hints: " .. (not enabled and "ON" or "OFF"),
            vim.log.levels.INFO,
            { title = "LSP" }
        )
    else
        vim.notify("Inlay hints not supported in this Neovim version", vim.log.levels.WARN)
    end
end, "Toggle Inlay Hints")

-- Toggle Format-on-Save (<leader>uf)
map("n", "<leader>uf", function()
    vim.g.autoformat = not vim.g.autoformat
    vim.cmd.redrawstatus()
    vim.notify(
        "Format on Save: " .. (vim.g.autoformat and "ON" or "OFF"),
        vim.log.levels.INFO,
        { title = "Conform" }
    )
end, "Toggle Format on Save")

-- Scratch Buffer (<leader>. toggle, <leader>S browse saved scratch buffers)
map("n", "<leader>.", function()
    Snacks.scratch()
end, "Toggle Scratch Buffer")
map("n", "<leader>S", function()
    Snacks.scratch.select()
end, "Select Scratch Buffer")

-- Notification History (<leader>un)
map("n", "<leader>un", function()
    Snacks.notifier.show_history()
end, "Notification History")
