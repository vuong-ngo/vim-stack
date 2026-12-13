-- ================================================
-- File: init.lua
-- Entry point: sets leader keys and loads core modules and plugin specs.
-- ================================================

vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

require("config.options")
require("config.lazy")
require("config.autocmds")
require("config.keymaps")
require("config.tmux").setup()
require("config.tabline").setup()
require("config.statusline").setup()
