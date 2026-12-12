-- ================================================
-- Script: tmux.lua
-- Description: Zero-plugin Neovim <-> Tmux integration (seamless Ctrl+w hjkl navigation, split resizing, and companion Tmux runner pane).
-- ================================================

local M = {}

local dir_map = { h = "L", j = "D", k = "U", l = "R" }
local state = {
	runner_pane = nil,
	last_cmd = nil,
}

-- Seamless navigation across Neovim splits and Tmux panes
function M.navigate(dir)
	local win_before = vim.api.nvim_get_current_win()
	vim.cmd("wincmd " .. dir)
	if vim.api.nvim_get_current_win() == win_before and vim.env.TMUX then
		vim.system({ "tmux", "select-pane", "-" .. dir_map[dir] })
	end
end

local function in_tmux()
	if vim.env.TMUX and vim.env.TMUX ~= "" then
		return true
	end
	vim.notify("Not running inside Tmux. Use <C-/> for Snacks floating terminal.", vim.log.levels.INFO, { title = "Tmux" })
	return false
end

local function list_window_panes()
	local res = vim.system({ "tmux", "list-panes", "-F", "#{pane_id} #{pane_active}" }, { text = true }):wait()
	if res.code ~= 0 or not res.stdout then
		return {}
	end
	local panes = {}
	for line in res.stdout:gmatch("[^\r\n]+") do
		local id, active = line:match("^(%%%d+)%s+(%d)$")
		if id then
			table.insert(panes, { id = id, active = active == "1" })
		end
	end
	return panes
end

local function ensure_runner_pane()
	local panes = list_window_panes()
	-- Reuse remembered runner pane if it is still in this window and not active
	if state.runner_pane then
		for _, p in ipairs(panes) do
			if p.id == state.runner_pane and not p.active then
				return p.id
			end
		end
	end
	-- Otherwise pick the first non-active pane in the current window
	for _, p in ipairs(panes) do
		if not p.active then
			state.runner_pane = p.id
			return p.id
		end
	end
	-- No companion pane yet: create a 28% bottom split in current project dir without stealing focus
	local cwd = vim.fn.getcwd()
	local res = vim.system(
		{ "tmux", "split-window", "-v", "-l", "28%", "-d", "-P", "-F", "#{pane_id}", "-c", cwd },
		{ text = true }
	):wait()
	if res.code == 0 and res.stdout then
		local id = vim.trim(res.stdout)
		if id ~= "" then
			state.runner_pane = id
			return id
		end
	end
	return nil
end

local function send_to_pane(pane_id, text)
	vim.system({ "tmux", "send-keys", "-t", pane_id, "-l", text }):wait()
	vim.system({ "tmux", "send-keys", "-t", pane_id, "Enter" })
end

-- Create/focus companion Tmux runner pane
function M.focus_runner()
	if not in_tmux() then
		return
	end
	local pane_id = ensure_runner_pane()
	if pane_id then
		vim.system({ "tmux", "select-pane", "-t", pane_id })
	end
end

-- Prompt for a command and run it in the companion Tmux pane
function M.run_command()
	if not in_tmux() then
		return
	end
	vim.ui.input({ prompt = "Tmux Run ❯ ", default = state.last_cmd or "" }, function(input)
		if not input or vim.trim(input) == "" then
			return
		end
		local pane_id = ensure_runner_pane()
		if not pane_id then
			vim.notify("Failed to create or locate Tmux runner pane.", vim.log.levels.ERROR, { title = "Tmux" })
			return
		end
		state.last_cmd = input
		send_to_pane(pane_id, input)
	end)
end

-- Re-run the last command in the companion Tmux pane
function M.rerun_last()
	if not in_tmux() then
		return
	end
	if not state.last_cmd then
		M.run_command()
		return
	end
	local pane_id = ensure_runner_pane()
	if pane_id then
		send_to_pane(pane_id, state.last_cmd)
	end
end

-- Send current line or visual selection to the companion Tmux pane (REPL workflow)
function M.send_selection(is_visual)
	if not in_tmux() then
		return
	end
	local lines
	if is_visual then
		local start_line = vim.fn.line("v")
		local end_line = vim.fn.line(".")
		if start_line > end_line then
			start_line, end_line = end_line, start_line
		end
		lines = vim.api.nvim_buf_get_lines(0, start_line - 1, end_line, false)
		vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "n", false)
	else
		lines = { vim.api.nvim_get_current_line() }
	end

	local payload = table.concat(lines, "\n")
	if vim.trim(payload) == "" then
		return
	end
	local pane_id = ensure_runner_pane()
	if pane_id then
		send_to_pane(pane_id, payload)
	end
end

-- Toggle Tmux zoom on current pane directly from Neovim
function M.toggle_zoom()
	if not in_tmux() then
		return
	end
	vim.system({ "tmux", "resize-pane", "-Z" })
end

function M.setup()
	local map = function(mode, lhs, rhs, desc)
		vim.keymap.set(mode, lhs, rhs, { desc = desc, noremap = true, silent = true })
	end

	-- Seamless Neovim <-> Tmux navigation (Vim-native Ctrl+w + h/j/k/l)
	map("n", "<C-w>h", function() M.navigate("h") end, "Navigate Left (Nvim / Tmux)")
	map("n", "<C-w>j", function() M.navigate("j") end, "Navigate Down (Nvim / Tmux)")
	map("n", "<C-w>k", function() M.navigate("k") end, "Navigate Up (Nvim / Tmux)")
	map("n", "<C-w>l", function() M.navigate("l") end, "Navigate Right (Nvim / Tmux)")

	-- Ergonomic Neovim split resizing
	map("n", "<C-Up>", "<cmd>resize +2<CR>", "Increase Split Height")
	map("n", "<C-Down>", "<cmd>resize -2<CR>", "Decrease Split Height")
	map("n", "<C-Left>", "<cmd>vertical resize -4<CR>", "Decrease Split Width")
	map("n", "<C-Right>", "<cmd>vertical resize +4<CR>", "Increase Split Width")

	-- Tmux Runner & Zoom workflow (<leader>t)
	map("n", "<leader>tt", M.focus_runner, "Focus / Create Tmux Runner Pane")
	map("n", "<leader>tr", M.run_command, "Run Command in Tmux Pane")
	map("n", "<leader>tl", M.rerun_last, "Re-run Last Tmux Command")
	map("n", "<leader>ts", function() M.send_selection(false) end, "Send Line to Tmux Pane")
	map("x", "<leader>ts", function() M.send_selection(true) end, "Send Selection to Tmux Pane")
	map("n", "<leader>tz", M.toggle_zoom, "Toggle Tmux Pane Zoom")
end

return M
