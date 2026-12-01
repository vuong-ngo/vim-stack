-- ================================================
-- Script: dap.lua
-- Description: Interactive debugging (DAP) with breakpoints, step execution, variable inspection UI, and Mason integration.
-- ================================================

return {
	-- 1. nvim-dap (Core Debug Adapter Protocol client)
	{
		"mfussenegger/nvim-dap",
		dependencies = {
			"rcarriga/nvim-dap-ui",
			"jay-babu/mason-nvim-dap.nvim",
		},
		keys = {
			-- Standard debugging F-keys
			{ "<F5>", function() require("dap").continue() end, desc = "Debug: Start / Continue" },
			{ "<F9>", function() require("dap").toggle_breakpoint() end, desc = "Debug: Toggle Breakpoint" },
			{ "<F10>", function() require("dap").step_over() end, desc = "Debug: Step Over" },
			{ "<F11>", function() require("dap").step_into() end, desc = "Debug: Step Into" },
			{ "<S-F11>", function() require("dap").step_out() end, desc = "Debug: Step Out" },
			{ "<F12>", function() require("dap").step_out() end, desc = "Debug: Step Out" },
			{ "<S-F5>", function() require("dap").terminate() end, desc = "Debug: Stop / Terminate" },

			-- Leader shortcuts (<leader>d...)
			{ "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Toggle Breakpoint" },
			{
				"<leader>dB",
				function()
					vim.ui.input({ prompt = "Breakpoint condition: " }, function(input)
						if input and input ~= "" then
							require("dap").set_breakpoint(input)
						end
					end)
				end,
				desc = "Breakpoint Condition",
			},
			{ "<leader>dc", function() require("dap").continue() end, desc = "Continue / Start" },
			{ "<leader>di", function() require("dap").step_into() end, desc = "Step Into" },
			{ "<leader>do", function() require("dap").step_over() end, desc = "Step Over" },
			{ "<leader>dO", function() require("dap").step_out() end, desc = "Step Out" },
			{ "<leader>du", function() require("dapui").toggle() end, desc = "Toggle Debugger UI" },
			{ "<leader>dr", function() require("dap").repl.toggle() end, desc = "Toggle REPL Console" },
			{ "<leader>dt", function() require("dap").terminate() end, desc = "Terminate Session" },
			{ "<leader>dl", function() require("dap").run_last() end, desc = "Run Last Debug Session" },
		},
		config = function()
			-- Custom breakpoint & step signs
			vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DiagnosticError", linehl = "", numhl = "" })
			vim.fn.sign_define("DapBreakpointCondition", { text = "◆", texthl = "DiagnosticWarn", linehl = "", numhl = "" })
			vim.fn.sign_define("DapBreakpointRejected", { text = "", texthl = "DiagnosticHint", linehl = "", numhl = "" })
			vim.fn.sign_define("DapLogPoint", { text = "", texthl = "DiagnosticInfo", linehl = "", numhl = "" })
			vim.fn.sign_define("DapStopped", { text = "➜", texthl = "DiagnosticWarn", linehl = "Visual", numhl = "DiagnosticWarn" })
		end,
	},

	-- 2. nvim-dap-ui (Visual Debugger Panels: Scopes, Call Stack, Breakpoints, Watches)
	{
		"rcarriga/nvim-dap-ui",
		lazy = true,
		dependencies = {
			"mfussenegger/nvim-dap",
			"nvim-neotest/nvim-nio",
		},
		opts = {
			icons = { expanded = "▾", collapsed = "▸", current_frame = "▸" },
			mappings = {
				expand = { "<CR>", "<2-LeftMouse>" },
				open = "o",
				remove = "d",
				edit = "e",
				repl = "r",
				toggle = "t",
			},
			layouts = {
				{
					elements = {
						{ id = "scopes", size = 0.35 },
						{ id = "breakpoints", size = 0.20 },
						{ id = "stacks", size = 0.25 },
						{ id = "watches", size = 0.20 },
					},
					size = 40,
					position = "left",
				},
				{
					elements = {
						{ id = "repl", size = 0.6 },
						{ id = "console", size = 0.4 },
					},
					size = 10,
					position = "bottom",
				},
			},
			floating = {
				border = "rounded",
				mappings = {
					close = { "q", "<Esc>" },
				},
			},
		},
		config = function(_, opts)
			local dap = require("dap")
			local dapui = require("dapui")
			dapui.setup(opts)

			-- Automatically open/close DAP UI when debugging starts/ends
			dap.listeners.after.event_initialized["dapui_config"] = function()
				dapui.open()
			end
			dap.listeners.before.event_terminated["dapui_config"] = function()
				dapui.close()
			end
			dap.listeners.before.event_exited["dapui_config"] = function()
				dapui.close()
			end
		end,
	},

	-- 3. mason-nvim-dap (Bridges Mason packages directly to DAP)
	{
		"jay-babu/mason-nvim-dap.nvim",
		dependencies = {
			"mason-org/mason.nvim",
			"mfussenegger/nvim-dap",
		},
		cmd = { "DapInstall", "DapUninstall" },
		opts = {
			automatic_installation = true,
			handlers = {},
			ensure_installed = {},
		},
	},
}
