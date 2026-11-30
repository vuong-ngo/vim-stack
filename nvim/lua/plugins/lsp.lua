-- ================================================
-- Script: lsp.lua
-- Description: Configures Treesitter, Mason, native/lspconfig LSP servers, and Conform formatting directly via lazy.nvim (no LazyVim distro overhead).
-- ================================================

return {
	-- 1. Neovim Lua API Autocompletion & Types for config editing
	{
		"folke/lazydev.nvim",
		ft = "lua",
		opts = {
			library = {
				{ path = "${3rd}/luv/library", words = { "vim%.uv" } },
				{ path = "Snacks", words = { "Snacks" } },
			},
		},
	},

	-- 2. Treesitter Syntax Highlighting
	{
		"nvim-treesitter/nvim-treesitter",
		build = ":TSUpdate",
		event = { "BufReadPost", "BufNewFile" },
		opts = {
			ensure_installed = {
				"lua",
				"luadoc",
				"vim",
				"vimdoc",
				"query",
				"markdown",
				"markdown_inline",
				"bash",
			},
			auto_install = true,
			highlight = { enable = true },
			indent = { enable = true },
		},
		config = function(_, opts)
			local ok_configs, configs = pcall(require, "nvim-treesitter.configs")
			if ok_configs then
				configs.setup(opts)
			else
				local ok_ts, ts = pcall(require, "nvim-treesitter")
				if ok_ts and ts.setup then
					ts.setup(opts)
				end
			end
		end,
	},

	-- 3. Mason (Install LSP servers, formatters, and tools on demand)
	{
		"mason-org/mason.nvim",
		cmd = "Mason",
		build = ":MasonUpdate",
		keys = { { "<leader>cm", "<cmd>Mason<cr>", desc = "Mason Info" } },
		opts = {
			ui = {
				border = "rounded",
				icons = {
					package_installed = "✓",
					package_pending = "➜",
					package_uninstalled = "✗",
				},
			},
		},
	},

	-- 4. Mason-LSPConfig (Bridges Mason packages to Neovim LSP)
	{
		"mason-org/mason-lspconfig.nvim",
		event = { "BufReadPost", "BufNewFile" },
		dependencies = {
			"mason-org/mason.nvim",
			"neovim/nvim-lspconfig",
		},
		opts = {
			ensure_installed = { "lua_ls", "bashls", "marksman" },
			automatic_enable = true,
		},
	},

	-- 5. Nvim-LSPConfig (Server configurations + Blink.cmp capabilities)
	{
		"neovim/nvim-lspconfig",
		event = { "BufReadPost", "BufNewFile" },
		opts = {
			servers = {
				lua_ls = {
					settings = {
						Lua = {
							diagnostics = { globals = { "vim" } },
							workspace = { checkThirdParty = false },
							telemetry = { enable = false },
						},
					},
				},
				bashls = {},
				marksman = {},
			},
		},
		config = function(_, opts)
			local capabilities = vim.lsp.protocol.make_client_capabilities()
			local ok_blink, blink = pcall(require, "blink.cmp")
			if ok_blink and blink.get_lsp_capabilities then
				capabilities = blink.get_lsp_capabilities(capabilities)
			end

			if vim.lsp and vim.lsp.config then
				vim.lsp.config("*", { capabilities = capabilities })
				for server, server_opts in pairs(opts.servers or {}) do
					server_opts.capabilities = vim.tbl_deep_extend("force", capabilities, server_opts.capabilities or {})
					vim.lsp.config(server, server_opts)
					vim.lsp.enable(server)
				end
			else
				local lspconfig = require("lspconfig")
				for server, server_opts in pairs(opts.servers or {}) do
					server_opts.capabilities = vim.tbl_deep_extend("force", capabilities, server_opts.capabilities or {})
					lspconfig[server].setup(server_opts)
				end
			end

			-- Dynamic handler: any server installed via Mason is automatically configured with blink.cmp capabilities
			local ok_mason_lsp, mason_lspconfig = pcall(require, "mason-lspconfig")
			if ok_mason_lsp and mason_lspconfig.setup_handlers then
				mason_lspconfig.setup_handlers({
					function(server_name)
						if opts.servers and opts.servers[server_name] then
							return
						end
						local lspconfig = require("lspconfig")
						lspconfig[server_name].setup({
							capabilities = capabilities,
						})
					end,
				})
			end
		end,
	},

	-- 6. Conform (On-demand formatting via <leader>cf)
	{
		"stevearc/conform.nvim",
		cmd = { "ConformInfo" },
		opts = {
			formatters_by_ft = {
				lua = { "stylua" },
				sh = { "shfmt" },
				bash = { "shfmt" },
				markdown = { "prettier" },
				["markdown.mdx"] = { "prettier" },
			},
		},
	},
}
