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

	-- 2. Treesitter Syntax Highlighting (uses `main` branch for Neovim 0.12+)
	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		lazy = false,
		build = ":TSUpdate",
		config = function()
			local ok_ts, ts = pcall(require, "nvim-treesitter")
			if ok_ts and ts.setup then
				ts.setup({})
			end

			local mason_ts = vim.fn.stdpath("data") .. "/mason/bin"
			if vim.fn.isdirectory(mason_ts) == 1 and not vim.env.PATH:find(mason_ts, 1, true) then
				vim.env.PATH = mason_ts .. ":" .. vim.env.PATH
			end

			if ok_ts and ts.install and vim.fn.executable("tree-sitter") == 1 then
				vim.schedule(function()
					local ensure = {
						"lua",
						"luadoc",
						"vim",
						"vimdoc",
						"query",
						"markdown",
						"markdown_inline",
						"bash",
						"json",
						"yaml",
						"toml",
						"diff",
						"python",
						"javascript",
						"typescript",
						"tsx",
						"html",
						"css",
						"go",
						"rust",
						"c",
						"cpp",
						"sql",
						"dockerfile",
						"regex",
					}
					local installed = ts.get_installed and ts.get_installed() or {}
					local missing = vim.tbl_filter(function(lang)
						return not vim.tbl_contains(installed, lang)
					end, ensure)
					if #missing > 0 then
						ts.install(missing)
					end
				end)
			end

			vim.api.nvim_create_autocmd("FileType", {
				group = vim.api.nvim_create_augroup("TreesitterFeatures", { clear = true }),
				callback = function(ev)
					if pcall(vim.treesitter.start, ev.buf) then
						if ok_ts and ts.indentexpr then
							vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
						end
						for _, win in ipairs(vim.fn.win_findbuf(ev.buf)) do
							vim.wo[win][0].foldmethod = "expr"
							vim.wo[win][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
						end
					end
				end,
			})
		end,
	},

	-- 2b. Treesitter Context (Sticky function/class header at top of window)
	{
		"nvim-treesitter/nvim-treesitter-context",
		event = { "BufReadPost", "BufNewFile" },
		keys = {
			{
				"<leader>uc",
				function()
					require("treesitter-context").toggle()
				end,
				desc = "Toggle Sticky Code Context",
			},
		},
		opts = {
			max_lines = 3,
			multiline_threshold = 1,
			trim_scope = "outer",
		},
	},

	-- 3. Mason (Install LSP servers and formatters on demand via :Mason)
	{
		"mason-org/mason.nvim",
		cmd = "Mason",
		build = ":MasonUpdate",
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
		dependencies = { "saghen/blink.cmp" },
		event = { "BufReadPost", "BufNewFile" },
		opts = {
			servers = {
				lua_ls = {
					settings = {
						Lua = {
							diagnostics = { globals = { "vim" } },
							hint = { enable = true },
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
				-- Neovim 0.11+ native LSP config (mason-lspconfig handles automatic_enable)
				vim.lsp.config("*", { capabilities = capabilities })
				for server, server_opts in pairs(opts.servers or {}) do
					server_opts.capabilities = vim.tbl_deep_extend("force", capabilities, server_opts.capabilities or {})
					vim.lsp.config(server, server_opts)
				end
			else
				local lspconfig = require("lspconfig")
				for server, server_opts in pairs(opts.servers or {}) do
					server_opts.capabilities = vim.tbl_deep_extend("force", capabilities, server_opts.capabilities or {})
					lspconfig[server].setup(server_opts)
				end
			end
		end,
	},

	-- 6. Conform (Format via <leader>cf + optional Format-on-Save toggle via <leader>uf)
	{
		"stevearc/conform.nvim",
		event = { "BufWritePre" },
		cmd = { "ConformInfo" },
		opts = function()
			local web = { "biome", "prettierd", "prettier", stop_after_first = true }
			return {
				format_on_save = function()
					if not vim.g.autoformat then
						return
					end
					return { timeout_ms = 1000, lsp_format = "fallback" }
				end,
				default_format_opts = {
					lsp_format = "fallback",
				},
				formatters_by_ft = {
					lua = { "stylua" },
					sh = { "shfmt" },
					bash = { "shfmt" },
					python = { "ruff_format", "black", stop_after_first = true },
					go = { "gofumpt", "gofmt", stop_after_first = true },
					rust = { "rustfmt" },
					c = { "clang-format" },
					cpp = { "clang-format" },
					sql = { "sqlfluff", "sqlfmt", stop_after_first = true },
					toml = { "taplo" },
					javascript = web,
					javascriptreact = web,
					typescript = web,
					typescriptreact = web,
					html = web,
					css = web,
					scss = web,
					json = web,
					jsonc = web,
					yaml = { "prettierd", "prettier", stop_after_first = true },
					markdown = { "prettierd", "prettier", stop_after_first = true },
					["markdown.mdx"] = { "prettierd", "prettier", stop_after_first = true },
				},
			}
		end,
	},

	-- 7. Nvim-Lint (Lightweight async linting; runs only when linter binary is installed)
	{
		"mfussenegger/nvim-lint",
		event = { "BufReadPost", "BufWritePost", "InsertLeave" },
		config = function()
			local lint = require("lint")
			lint.linters_by_ft = {
				sh = { "shellcheck" },
				bash = { "shellcheck" },
				python = { "ruff" },
				javascript = { "eslint_d" },
				javascriptreact = { "eslint_d" },
				typescript = { "eslint_d" },
				typescriptreact = { "eslint_d" },
				dockerfile = { "hadolint" },
			}

			local function try_installed_linters()
				local names = lint._resolve_linter_by_ft(vim.bo.filetype)
				local available = vim.tbl_filter(function(name)
					local linter = lint.linters[name]
					if type(linter) == "function" then
						linter = linter()
					end
					local cmd = linter and linter.cmd
					if type(cmd) == "function" then
						cmd = cmd()
					end
					return cmd and vim.fn.executable(cmd) == 1
				end, names)
				if #available > 0 then
					lint.try_lint(available)
				end
			end

			vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
				group = vim.api.nvim_create_augroup("AsyncNvimLint", { clear = true }),
				callback = try_installed_linters,
			})
		end,
	},
}
