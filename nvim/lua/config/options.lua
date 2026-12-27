-- ================================================
-- File: options.lua
-- Core editor options: clipboard, display, indentation, search, splits, undo, and diagnostics.
-- ================================================

-- Sync clipboard between OS and Neovim (safe for local and SSH sessions)
vim.opt.clipboard = vim.env.SSH_CONNECTION and "" or "unnamedplus"
vim.opt.mouse = "a"

-- Line numbers: Absolute numbering (1, 2, 3...)
vim.opt.number = true
vim.opt.relativenumber = false
vim.opt.signcolumn = "yes"
vim.opt.cursorline = true
vim.opt.termguicolors = true
-- Inherit terminal opacity; nonzero blend makes Catppuccin use a solid popup background.
vim.opt.pumblend = 0
vim.opt.winblend = 0
vim.opt.winborder = "rounded" -- Consistent rounded borders for floating windows
vim.opt.wrap = true
vim.opt.linebreak = true
vim.opt.scrolloff = 8
vim.opt.sidescrolloff = 8
vim.opt.foldcolumn = "auto:1"
vim.opt.foldlevel = 99
vim.opt.foldlevelstart = 99

-- Spell checking: Disabled globally to prevent underline noise
vim.opt.spell = false
vim.opt.spelllang = { "en" }

-- Indentation: 4 spaces default fallback
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4
vim.opt.expandtab = true
vim.opt.autoindent = true
vim.opt.smartindent = true
vim.opt.shiftround = true

-- Code Formatting:
-- Format-on-demand via <leader>cf (configured in conform.nvim); respect project .editorconfig
vim.g.autoformat = false -- Format-on-save is opt-in via <leader>uf
vim.g.editorconfig = true

-- Search settings
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.incsearch = true
vim.opt.hlsearch = true
vim.opt.inccommand = "split" -- Live preview for :%s search & replace in a split

-- Split window placement: new windows open right and below
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.splitkeep = "screen" -- Keep the current view stable when splits change

-- Performance & History
vim.opt.updatetime = 250
vim.opt.timeoutlen = 300
vim.opt.ttimeoutlen = 10 -- Snappier terminal key-sequence handling
vim.opt.undofile = true -- Persistent undo history across restarts
vim.opt.swapfile = false -- Disable swap files
vim.opt.backup = false
vim.opt.writebackup = false
vim.opt.modeline = false -- Prevent false-positive E518 errors on text matching "vi: ..." / "vim: ..."
vim.opt.autoread = true
vim.opt.confirm = true -- Confirm dialog before closing modified files

-- Global statusline and empty-line fill character (mode is rendered by statusline.lua)
vim.opt.laststatus = 3
vim.opt.showmode = false
vim.opt.fillchars = {
	eob = " ",
	foldopen = "",
	foldclose = "",
	fold = " ",
	foldsep = " ",
}
vim.opt.shortmess:append("I")

-- Whitespace display
vim.opt.list = true
vim.opt.listchars = {
	tab = "▸ ",
	trail = "·",
	extends = "❯",
	precedes = "❮",
	nbsp = "␣",
}

-- Diagnostics configuration
vim.diagnostic.config({
	severity_sort = true,
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = " ",
			[vim.diagnostic.severity.WARN] = " ",
			[vim.diagnostic.severity.INFO] = " ",
			[vim.diagnostic.severity.HINT] = "󰌵 ",
		},
	},
	virtual_text = {
		spacing = 4,
		source = "if_many",
		prefix = "●",
	},
	float = {
		border = "rounded",
		source = true,
	},
})
