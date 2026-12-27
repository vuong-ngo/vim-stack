-- ================================================
-- File: lsp.lua
-- Treesitter parsers/features, Mason package installer, LSP server configuration, and Conform formatting.
-- ================================================

return {
	-- 1. Treesitter (`main` branch for Neovim 0.12+)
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
						"c",
						"cpp",
						"rust",
						"go",
						"python",
						"bash",
						"lua",
						"vim",
						"vimdoc",
						"query",
						"json",
						"yaml",
						"toml",
						"sql",
						"dockerfile",
						"diff",
						"markdown",
						"markdown_inline",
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

			local SKIP_TS_INDENT = { python = true, yaml = true }

			vim.api.nvim_create_autocmd("FileType", {
				group = vim.api.nvim_create_augroup("TreesitterFeatures", { clear = true }),
				callback = function(ev)
					if vim.bo[ev.buf].buftype ~= "" then
						return
					end
					if pcall(vim.treesitter.start, ev.buf) then
						if ok_ts and ts.indentexpr and not SKIP_TS_INDENT[vim.bo[ev.buf].filetype] then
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

	-- 2. Mason (LSP and formatter installer via :Mason)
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

	-- 3. Mason-LSPConfig (auto-enables LSP servers installed via :Mason; nothing auto-installed)
	{
		"mason-org/mason-lspconfig.nvim",
		event = { "BufReadPost", "BufNewFile" },
		dependencies = {
			"mason-org/mason.nvim",
			"neovim/nvim-lspconfig",
		},
		opts = {
			ensure_installed = {},
			automatic_enable = true,
		},
	},

	-- 4. Nvim-LSPConfig (server configs and blink.cmp capabilities)
	{
		"neovim/nvim-lspconfig",
		dependencies = { "saghen/blink.cmp" },
		event = { "BufReadPost", "BufNewFile" },
		opts = {
			servers = {
				lua_ls = {
					settings = {
						Lua = {
							diagnostics = { globals = { "vim", "Snacks" } },
							hint = { enable = true },
							workspace = { checkThirdParty = false },
							telemetry = { enable = false },
						},
					},
				},
				bashls = {},
				marksman = {},
				pyright = {
					settings = {
						pyright = {
							disableOrganizeImports = true, -- Handled by ruff
						},
					},
				},
				ruff = {
					on_attach = function(client)
						-- Let pyright handle hover documentation without duplicates
						client.server_capabilities.hoverProvider = false
					end,
				},
			},
		},
		config = function(_, opts)
			local capabilities = vim.lsp.protocol.make_client_capabilities()
			local ok_blink, blink = pcall(require, "blink.cmp")
			if ok_blink and blink.get_lsp_capabilities then
				capabilities = blink.get_lsp_capabilities(capabilities)
			end

			-- Neovim 0.11+ native LSP config (mason-lspconfig handles automatic_enable)
			vim.lsp.config("*", { capabilities = capabilities })
			for server, server_opts in pairs(opts.servers or {}) do
				server_opts.capabilities = vim.tbl_deep_extend("force", capabilities, server_opts.capabilities or {})
				vim.lsp.config(server, server_opts)
			end
		end,
	},

	-- 5. Conform (document formatting via <leader>cf, project formatting via <leader>cF, format-on-save via <leader>uf)
	{
		"stevearc/conform.nvim",
		event = { "BufWritePre" },
		cmd = { "ConformInfo", "FormatProject" },
		keys = {
			{ "<leader>cF", "<cmd>FormatProject<CR>", desc = "Format Project" },
		},
		opts = function()
			local function buf_dir(bufnr)
				local name = vim.api.nvim_buf_get_name(bufnr)
				return name ~= "" and vim.fn.fnamemodify(name, ":p:h") or vim.fn.getcwd()
			end

			local function file_contains(path, pattern)
				if not path or vim.fn.filereadable(path) == 0 then
					return false
				end
				local f = io.open(path, "r")
				if not f then
					return false
				end
				local content = f:read("*a") or ""
				f:close()
				return content:find(pattern) ~= nil
			end

			-- Prioritize the formatter declared by the project's config files (.prettierrc*, biome.json*, pyproject.toml)
			local function web_formatters(bufnr)
				local dir = buf_dir(bufnr)
				if vim.fs.find({ "biome.json", "biome.jsonc" }, { path = dir, upward = true })[1] then
					return { "biome", "prettierd", "prettier", stop_after_first = true }
				end
				return { "prettierd", "prettier", "biome", stop_after_first = true }
			end

			local function python_formatters(bufnr)
				local dir = buf_dir(bufnr)
				local conform = require("conform")
				local pyproj = vim.fs.find({ "pyproject.toml" }, { path = dir, upward = true })[1]
				local has_ruff_cfg = vim.fs.find({ "ruff.toml", ".ruff.toml" }, { path = dir, upward = true })[1]
					or file_contains(pyproj, "%[tool%.ruff")
				if
					not has_ruff_cfg
					and file_contains(pyproj, "%[tool%.black%]")
					and conform.get_formatter_info("black", bufnr).available
				then
					return { "black" }
				end
				if conform.get_formatter_info("ruff_format", bufnr).available then
					return { "ruff_organize_imports", "ruff_format" }
				end
				return { "black" }
			end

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
				formatters = {
					["clang-format"] = {
						prepend_args = { "--style=file", "--fallback-style=LLVM" },
					},
				},
				formatters_by_ft = {
					lua = { "stylua" },
					sh = { "shfmt" },
					bash = { "shfmt" },
					python = python_formatters,
					go = { "gofumpt", "gofmt", stop_after_first = true },
					rust = { "rustfmt" },
					c = { "clang-format" },
					cpp = { "clang-format" },
					sql = { "sqlfluff", "sqlfmt", stop_after_first = true },
					toml = { "taplo" },
					javascript = web_formatters,
					javascriptreact = web_formatters,
					typescript = web_formatters,
					typescriptreact = web_formatters,
					html = web_formatters,
					css = web_formatters,
					scss = web_formatters,
					json = web_formatters,
					jsonc = web_formatters,
					yaml = { "prettierd", "prettier", stop_after_first = true },
					markdown = { "prettierd", "prettier", stop_after_first = true },
					["markdown.mdx"] = { "prettierd", "prettier", stop_after_first = true },
				},
			}
		end,
		config = function(_, opts)
			local conform = require("conform")
			conform.setup(opts)

			local uv = vim.uv or vim.loop
			local root_markers = {
				".git",
				".editorconfig",
				"biome.json",
				"biome.jsonc",
				".prettierrc",
				".prettierrc.json",
				"prettier.config.js",
				"package.json",
				"pyproject.toml",
				"ruff.toml",
				"Cargo.toml",
				"rustfmt.toml",
				"stylua.toml",
				"go.mod",
				".clang-format",
			}

			local function list_files(root)
				local files = {}
				-- Respect .gitignore even when root is a subdirectory inside a Git repository
				local git_check = vim.system({ "git", "-C", root, "rev-parse", "--is-inside-work-tree" }, { text = true }):wait()
				if git_check.code == 0 and vim.trim(git_check.stdout or "") == "true" then
					local res = vim.system(
						{ "git", "-C", root, "ls-files", "--cached", "--others", "--exclude-standard", "-z" },
						{ text = false }
					):wait()
					if res.code == 0 and res.stdout then
						for rel in res.stdout:gmatch("[^%z]+") do
							table.insert(files, root .. "/" .. rel)
						end
						return files
					end
				end
				if vim.fn.executable("fd") == 1 then
					local res = vim.system({
						"fd", "--type", "f", "--print0",
						"--exclude", ".git", "--exclude", "node_modules", "--exclude", ".venv",
						"--exclude", "target", "--exclude", "dist", "--exclude", "build",
						".", root,
					}, { text = false }):wait()
					if res.code == 0 and res.stdout then
						for abs in res.stdout:gmatch("[^%z]+") do
							table.insert(files, abs)
						end
						return files
					end
				end
				return files
			end

			-- :FormatProject [dir] — async project-wide formatting via conform.nvim (single source of truth)
			local formatting_project = false
			vim.api.nvim_create_user_command("FormatProject", function(cmd)
				if formatting_project then
					vim.notify("FormatProject is already running.", vim.log.levels.WARN, { title = "Conform" })
					return
				end

				local start = (cmd.args ~= "" and vim.fn.fnamemodify(cmd.args, ":p"):gsub("/$", ""))
					or (vim.api.nvim_buf_get_name(0) ~= "" and vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":p:h"))
					or vim.fn.getcwd()
				local marker = cmd.args == "" and vim.fs.find(root_markers, { path = start, upward = true })[1] or nil
				local root = marker and vim.fn.fnamemodify(marker, ":h") or start
				if vim.fn.isdirectory(root) == 0 then
					vim.notify("Directory not found: " .. root, vim.log.levels.ERROR, { title = "Conform" })
					return
				end

				-- Require saving dirty buffers inside target project first
				local open_by_path = {}
				local dirty = {}
				local real_root = uv.fs_realpath(root) or root
				local prefix = real_root:gsub("/$", "") .. "/"
				for _, b in ipairs(vim.api.nvim_list_bufs()) do
					if vim.api.nvim_buf_is_valid(b) and vim.bo[b].buflisted then
						local p = vim.api.nvim_buf_get_name(b)
						if p ~= "" then
							local rp = uv.fs_realpath(p) or p
							open_by_path[rp] = b
							if vim.bo[b].modified and rp:sub(1, #prefix) == prefix then
								table.insert(dirty, vim.fn.fnamemodify(p, ":t"))
							end
						end
					end
				end
				if #dirty > 0 then
					vim.notify("Save unsaved buffers first (:wa): " .. table.concat(dirty, ", "), vim.log.levels.WARN, { title = "Conform" })
					return
				end

				local candidates = {}
				for _, abs in ipairs(list_files(root)) do
					local st = uv.fs_lstat(abs)
					if st and st.type == "file" and st.size > 0 and st.size <= 1048576 then
						local ft = vim.filetype.match({ filename = abs })
						if ft and opts.formatters_by_ft[ft] then
							table.insert(candidates, { path = abs, ft = ft })
						end
					end
				end
				if #candidates == 0 then
					vim.notify("No supported files found in " .. root, vim.log.levels.INFO, { title = "Conform" })
					return
				end

				if not cmd.bang then
					local name = vim.fn.fnamemodify(root, ":t")
					if vim.fn.confirm(string.format("Format up to %d file(s) in '%s'?", #candidates, name), "&Yes\n&No", 2) ~= 1 then
						return
					end
				end

				formatting_project = true
				local formatted, changed = 0, 0
				local skipped_by_ft = {}
				local t0 = uv.hrtime()
				local idx = 1

				local function mark_skipped(ft)
					skipped_by_ft[ft] = (skipped_by_ft[ft] or 0) + 1
				end

				local function finish()
					formatting_project = false
					vim.cmd("silent! checktime")
					local elapsed = (uv.hrtime() - t0) / 1e9
					local msg = string.format("Formatted %d file(s) (%d updated) in %.2fs", formatted, changed, elapsed)
					local skipped_parts = {}
					for ft, n in pairs(skipped_by_ft) do
						table.insert(skipped_parts, string.format("%s (%d)", ft, n))
					end
					if #skipped_parts > 0 then
						table.sort(skipped_parts)
						msg = msg .. "\nSkipped (no CLI formatter): " .. table.concat(skipped_parts, ", ")
					end
					vim.notify(msg, vim.log.levels.INFO, { title = "Conform" })
				end

				local function next_item()
					if idx > #candidates then
						finish()
						return
					end
					local item = candidates[idx]
					idx = idx + 1

					local open_buf = open_by_path[uv.fs_realpath(item.path) or item.path]
					if open_buf and vim.api.nvim_buf_is_valid(open_buf) then
						conform.format({ bufnr = open_buf, async = true, quiet = true, lsp_format = "fallback" }, function(err, did_edit)
							if err then
								mark_skipped(item.ft)
							else
								formatted = formatted + 1
								if did_edit or vim.bo[open_buf].modified then
									local prev_auto = vim.g.autoformat
									vim.g.autoformat = false
									pcall(vim.api.nvim_buf_call, open_buf, function()
										vim.cmd("silent write")
									end)
									vim.g.autoformat = prev_auto
									changed = changed + 1
								end
							end
							vim.schedule(next_item)
						end)
						return
					end

					local f = io.open(item.path, "rb")
					if not f then
						mark_skipped(item.ft)
						vim.schedule(next_item)
						return
					end
					local raw = f:read("*a")
					f:close()

					-- Remove any stale unloaded buffer holding this path so nvim_buf_set_name always succeeds
					local stale = vim.fn.bufnr(item.path)
					if stale ~= -1 and not vim.api.nvim_buf_is_loaded(stale) then
						pcall(vim.api.nvim_buf_delete, stale, { force = true })
					end

					local tmp = vim.api.nvim_create_buf(false, true)
					vim.bo[tmp].filetype = item.ft
					local named = pcall(vim.api.nvim_buf_set_name, tmp, item.path)
					local avail = named and conform.list_formatters(tmp) or {}
					if #avail == 0 then
						vim.api.nvim_buf_delete(tmp, { force = true })
						mark_skipped(item.ft)
						vim.schedule(next_item)
						return
					end

					local crlf = raw:find("\r\n", 1, true) ~= nil
					local norm = crlf and raw:gsub("\r\n", "\n") or raw
					local trimmed = norm:sub(-1) == "\n" and norm:sub(1, -2) or norm
					vim.api.nvim_buf_set_lines(tmp, 0, -1, false, vim.split(trimmed, "\n", { plain = true }))
					vim.bo[tmp].fileformat = crlf and "dos" or "unix"

					conform.format({ bufnr = tmp, async = true, quiet = true, lsp_format = "never" }, function(err)
						if not err and vim.api.nvim_buf_is_valid(tmp) then
							formatted = formatted + 1
							local new_lines = vim.api.nvim_buf_get_lines(tmp, 0, -1, false)
							local sep = crlf and "\r\n" or "\n"
							local out = (#new_lines > 0) and (table.concat(new_lines, sep) .. sep) or ""
							if out ~= raw then
								local wf = io.open(item.path, "wb")
								if wf then
									wf:write(out)
									wf:close()
									changed = changed + 1
								end
							end
						else
							mark_skipped(item.ft)
						end
						if vim.api.nvim_buf_is_valid(tmp) then
							vim.api.nvim_buf_delete(tmp, { force = true })
						end
						vim.schedule(next_item)
					end)
				end

				next_item()
			end, { nargs = "?", bang = true, complete = "dir", desc = "Format all supported files in project" })
		end,
	},
}
