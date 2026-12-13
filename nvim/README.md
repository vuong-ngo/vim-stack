# Neovim Configuration

Modular Neovim 0.11+ configuration managed directly with `lazy.nvim` (15 plugins, `defaults.lazy = true`).

---

## Directory Structure

```text
~/.config/nvim/
├── init.lua                 # Leader keys and module load order
├── install-deps.sh          # OS package installer (ripgrep, fd, tree-sitter-cli, clipboard)
├── README.md                # Configuration reference
└── lua/
    ├── config/
    │   ├── lazy.lua         # lazy.nvim bootstrap (defaults.lazy = true, rounded UI border)
    │   ├── options.lua      # Editor options, clipboard, indentation, diagnostics signs/virtual text
    │   ├── keymaps.lua      # Core keymaps and :Lex / :Bd / :Bdo commands
    │   ├── tmux.lua         # <C-w>h/j/k/l Neovim-Tmux navigation and <C-Arrow> split resize
    │   ├── tabline.lua      # Native buffer tabline (cwd, devicons, per-buffer & workspace diagnostics)
    │   ├── statusline.lua   # Native global statusline (◆ mode, Git, diagnostics, LSP, indent, Ln/Col)
    │   └── autocmds.lua     # Yank highlight, checktime reload, cursor restore, auto-mkdir, split resize
    └── plugins/
        ├── ui.lua           # catppuccin, nvim-web-devicons, nvim-highlight-colors
        ├── editor.lua       # snacks.nvim, which-key.nvim, gitsigns.nvim
        ├── coding.lua       # blink.cmp, friendly-snippets, mini.pairs
        └── lsp.lua          # nvim-treesitter, mason.nvim, mason-lspconfig.nvim, nvim-lspconfig, conform.nvim
```

---

## Plugins (15)

| Module       | Plugin                               | Load Trigger                   | Purpose                                                                           |
| :----------- | :----------------------------------- | :----------------------------- | :-------------------------------------------------------------------------------- |
| `lazy.lua`   | `folke/lazy.nvim`                    | Startup                        | Plugin manager                                                                    |
| `ui.lua`     | `catppuccin/nvim`                    | Startup                        | Mocha colorscheme (`transparent_background = true`), `#89b4fa` float borders      |
| `ui.lua`     | `nvim-tree/nvim-web-devicons`        | On demand                      | Filetype icons for tabline, statusline, and Snacks picker                         |
| `ui.lua`     | `brenoprata10/nvim-highlight-colors` | `ft` / `:HighlightColors`      | Inline color swatch for HEX, RGB, HSL, CSS variables, and Tailwind                |
| `editor.lua` | `folke/snacks.nvim`                  | Startup                        | Dashboard, explorer, pickers, floating terminal, bigfile, notifier, scratch       |
| `editor.lua` | `folke/which-key.nvim`               | `VeryLazy`                     | Keybinding popup (`preset = "helix"`)                                             |
| `editor.lua` | `lewis6991/gitsigns.nvim`            | `BufReadPost` / `BufNewFile`   | Gutter diff signs, hunk actions, line blame, statusline diff counts               |
| `coding.lua` | `saghen/blink.cmp`                   | `InsertEnter` / LSP dep        | Completion menu (`lsp`, `path`, `snippets`, `buffer`), ghost text, signature help |
| `coding.lua` | `rafamadriz/friendly-snippets`       | Dep of `blink.cmp`             | Snippet collection                                                                |
| `coding.lua` | `echasnovski/mini.pairs`             | `InsertEnter`                  | Auto-close brackets and quotes in insert mode                                     |
| `lsp.lua`    | `nvim-treesitter/nvim-treesitter`    | Startup (`main` branch)        | AST highlighting, folding, and indentation (25 parsers)                           |
| `lsp.lua`    | `mason-org/mason.nvim`               | `:Mason` / dep                 | Installer for LSP servers and formatters (`border = "rounded"`)                   |
| `lsp.lua`    | `mason-org/mason-lspconfig.nvim`     | `BufReadPost` / `BufNewFile`   | Auto-enables LSP servers installed via Mason (`automatic_enable = true`)          |
| `lsp.lua`    | `neovim/nvim-lspconfig`              | `BufReadPost` / `BufNewFile`   | Default LSP server configs + `blink.cmp` capabilities (`vim.lsp.config`)          |
| `lsp.lua`    | `stevearc/conform.nvim`              | `BufWritePre` / `:ConformInfo` | External formatters (`<leader>cf`, `<leader>uf`) with LSP fallback                |

---

## Keybindings

`<leader>` is `<Space>`. Mappings are grouped into 5 prefixes (`c` Code & LSP, `f` Find & Symbols, `g` Git & Diff, `u` UI & Toggles, `x` Diagnostics).

### Navigation, Buffers & Find

| Shortcut / Command                         | Action                                                               |
| :----------------------------------------- | :------------------------------------------------------------------- |
| `<leader>e` / `:Lex` / `:Lexplore`         | Toggle `Snacks.explorer` sidebar (`hidden = true`, `ignored = true`) |
| `H` / `L`                                  | Previous / next buffer (`:bd` / `:bdo` use `Snacks.bufdelete`)       |
| `<leader>1..9`                             | Jump to buffer index on tabline                                      |
| `<C-w>h/j/k/l`                             | Navigate Neovim splits and Tmux panes                                |
| `<C-Arrow>`                                | Resize active split                                                  |
| `<A-j>` / `<A-k>` _(n/x)_                  | Move current line or visual selection down / up                      |
| `<leader><space>`                          | Smart file picker (`Snacks.picker.smart`)                            |
| `<C-p>` / `<leader>ff`                     | Find files (`hidden = true`)                                         |
| `<leader>fg` / `<leader>fw`                | Live grep / grep word or visual selection (`rg`)                     |
| `<leader>fb`                               | Open buffers                                                         |
| `<leader>fs` / `<leader>fS`                | Document / workspace LSP symbols                                     |
| `<leader>fm` / `<leader>f"` / `<leader>fu` | Marks / registers / undo tree                                        |
| `<leader>fh` / `<leader>fk` / `<leader>fR` | Help tags / keymaps / resume last picker                             |

### Code, LSP & Formatting (`<leader>c`)

| Shortcut                        | Action                                                                          |
| :------------------------------ | :------------------------------------------------------------------------------ |
| `gd` / `gr` / `gI` / `gy`       | Definitions / references / implementations / type definitions (`Snacks.picker`) |
| `K`                             | Hover documentation                                                             |
| `<leader>ca` _(n/x)_            | Code action                                                                     |
| `<leader>cr`                    | Rename symbol                                                                   |
| `<leader>cf` _(n/v)_            | Format document (`conform.nvim`, fallback to LSP)                               |
| `<leader>cF` / `:FormatProject` | Format all supported files in project (respects `.gitignore`, async CLI)        |
| `<leader>cL`                    | `:checkhealth vim.lsp`                                                          |

### Diagnostics & Quickfix (`<leader>x`)

| Shortcut                    | Action                                 |
| :-------------------------- | :------------------------------------- |
| `[d` / `]d`                 | Previous / next diagnostic (built-in)  |
| `[e` / `]e`                 | Previous / next error                  |
| `[q` / `]q`                 | Previous / next quickfix entry         |
| `<leader>xx` / `<leader>xd` | Workspace / buffer diagnostics picker  |
| `<leader>xl`                | Open diagnostic float for current line |

### Git (`<leader>g`)

| Shortcut                                                  | Action                                                     |
| :-------------------------------------------------------- | :--------------------------------------------------------- |
| `]h` / `[h`                                               | Next / previous hunk                                       |
| `<leader>ga` / `<leader>gu` / `<leader>gr`                | Stage / undo stage / reset hunk                            |
| `<leader>gp` / `<leader>gb` / `<leader>gd`                | Preview hunk / line blame / diff current file              |
| `<leader>gs` / `<leader>gl` / `<leader>gD` / `<leader>gB` | Git status / log / diff hunks / branches (`Snacks.picker`) |
| `ih` _(o/x)_                                              | Select Git hunk text object                                |

### UI, Terminal & Toggles (`<leader>u`)

| Shortcut                  | Action                                                                         |
| :------------------------ | :----------------------------------------------------------------------------- |
| `<leader>uf`              | Toggle format-on-save (`vim.g.autoformat`, statusline `󰉼 FMT`)                 |
| `<leader>uh`              | Toggle LSP inlay hints (statusline `󰅴 IH`)                                     |
| `<leader>.` / `<leader>S` | Toggle / select scratch buffer (`Snacks.scratch`)                              |
| `<leader>un`              | Notification history (`Snacks.notifier`)                                       |
| `<C-/>`                   | Toggle floating terminal (`Snacks.terminal`; `<Esc><Esc>` exits terminal mode) |
| `gcc` / `gc`              | Built-in line / visual comment toggle                                          |

---

## Formatting & Language Servers

- **LSP:** Open `:Mason` and install any supported server. `mason-lspconfig` automatically enables installed servers with `blink.cmp` capabilities. `pyright` (`disableOrganizeImports = true`) and `ruff` (`hoverProvider = false`) are configured to avoid duplicate hover and import diagnostics.
- **Formatting:** Configured in `lua/plugins/lsp.lua` (`conform.nvim`) with `lsp_format = "fallback"`: `stylua` (Lua), `shfmt` (Shell), `ruff_organize_imports` + `ruff_format` / `black` (Python), `gofumpt` / `gofmt` (Go), `rustfmt` (Rust), `clang-format` (C/C++), `sqlfluff` / `sqlfmt` (SQL), `taplo` (TOML), `biome` / `prettierd` / `prettier` (JS/TS/JSX/TSX/HTML/CSS/SCSS/JSON/YAML/Markdown). Format-on-save is disabled by default; toggle with `<leader>uf`.
- **Treesitter:** Installs 25 parsers when `tree-sitter` CLI is available and enables highlighting, folding, and indentation (skipping `buftype ~= ""` and `ts.indentexpr` on `python`/`yaml`).

---

## System Dependencies

```bash
chmod +x install-deps.sh && ./install-deps.sh
```

Required tools: `neovim` (>= 0.11), `git`, `ripgrep`, `fd`, `curl`, `unzip`, `tree-sitter-cli`, and `wl-clipboard` or `xclip`.
