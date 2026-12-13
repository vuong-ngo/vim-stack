-- ================================================
-- File: tmux.lua
-- Neovim <-> Tmux navigation via <C-w>h/j/k/l and split resizing via <C-Arrow>.
-- ================================================

local M = {}

local dir_map = { h = "L", j = "D", k = "U", l = "R" }

-- Seamless navigation across Neovim splits and Tmux panes
function M.navigate(dir)
	local win_before = vim.api.nvim_get_current_win()
	vim.cmd("wincmd " .. dir)
	if vim.api.nvim_get_current_win() == win_before and vim.env.TMUX then
		vim.system({ "tmux", "select-pane", "-" .. dir_map[dir] })
	end
end

function M.setup()
	local map = function(mode, lhs, rhs, desc)
		vim.keymap.set(mode, lhs, rhs, { desc = desc, noremap = true, silent = true })
	end

	-- Split and Tmux pane navigation
	map("n", "<C-w>h", function() M.navigate("h") end, "Navigate Left (Nvim / Tmux)")
	map("n", "<C-w>j", function() M.navigate("j") end, "Navigate Down (Nvim / Tmux)")
	map("n", "<C-w>k", function() M.navigate("k") end, "Navigate Up (Nvim / Tmux)")
	map("n", "<C-w>l", function() M.navigate("l") end, "Navigate Right (Nvim / Tmux)")

	-- Split resizing
	map("n", "<C-Up>", "<cmd>resize +2<CR>", "Increase Split Height")
	map("n", "<C-Down>", "<cmd>resize -2<CR>", "Decrease Split Height")
	map("n", "<C-Left>", "<cmd>vertical resize -4<CR>", "Decrease Split Width")
	map("n", "<C-Right>", "<cmd>vertical resize +4<CR>", "Increase Split Width")
end

return M
