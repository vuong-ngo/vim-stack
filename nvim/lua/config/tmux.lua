-- ================================================
-- File: tmux.lua
-- Neovim <-> Tmux navigation via <C-w>h/j/k/l (Normal & Terminal modes) and split resizing via <C-Arrow>.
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

local function navigate_from_terminal(dir)
	local term_escape = vim.api.nvim_replace_termcodes("<C-\\><C-n>", true, false, true)
	vim.api.nvim_feedkeys(term_escape, "n", false)
	vim.schedule(function()
		M.navigate(dir)
	end)
end

function M.setup()
	local map = function(mode, lhs, rhs, desc)
		vim.keymap.set(mode, lhs, rhs, { desc = desc, noremap = true, silent = true })
	end

	-- Split and Tmux pane navigation (Normal & Terminal modes)
	local dirs = {
		{ key = "h", label = "Left" },
		{ key = "j", label = "Down" },
		{ key = "k", label = "Up" },
		{ key = "l", label = "Right" },
	}
	for _, d in ipairs(dirs) do
		map("n", "<C-w>" .. d.key, function()
			M.navigate(d.key)
		end, "Navigate " .. d.label .. " (Nvim / Tmux)")
		map("t", "<C-w>" .. d.key, function()
			navigate_from_terminal(d.key)
		end, "Navigate " .. d.label .. " from Terminal")
	end

	-- Split resizing
	map("n", "<C-Up>", "<cmd>resize +2<CR>", "Increase Split Height")
	map("n", "<C-Down>", "<cmd>resize -2<CR>", "Decrease Split Height")
	map("n", "<C-Left>", "<cmd>vertical resize -4<CR>", "Decrease Split Width")
	map("n", "<C-Right>", "<cmd>vertical resize +4<CR>", "Increase Split Width")
end

return M
