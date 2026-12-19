# Neovim Configuration (Systems Engineer Minimal)

Lean, high-performance Neovim 0.11+ configuration managed with `lazy.nvim` (**13 plugins**, `defaults.lazy = true`) built for systems engineering (C/C++, Rust, Go, Python, Bash, Linux/infra configs).

---

## Directory Structure

```text
~/.config/nvim/
├── init.lua                 # Leader keys and module load order
├── install-deps.sh          # OS package installer (ripgrep, fd, tree-sitter-cli, clipboard)
├── lazy-lock.json           # Pinned lazy.nvim plugin versions
├── README.md                # Configuration reference
└── lua/
    ├── config/
    │   ├── lazy.lua         # lazy.nvim bootstrap (defaults.lazy = true, unused stdlib plugins disabled)
    │   ├── options.lua      # Editor options, clipboard, indentation, diagnostics
    │   ├── keymaps.lua      # Minimal keymaps grouped into 5 <leader> prefixes + :Lex / :Bd / :Bdo
    │   ├── tmux.lua         # <C-w>h/j/k/l Neovim-Tmux navigation (Normal & Terminal) + <C-Arrow> resize
    │   ├── tabline.lua      # Native buffer tabline (cwd, devicons, per-buffer & workspace diagnostics)
    │   ├── statusline.lua   # Native global statusline (◆ mode, Git, diagnostics, LSP, indent, Ln/Col)
    │   └── autocmds.lua     # Yank highlight, checktime reload, cursor restore, auto-mkdir, split resize
    └── plugins/
        ├── ui.lua           # catppuccin (transparent), nvim-web-devicons
        ├── editor.lua       # snacks.nvim (core modules only), which-key.nvim, gitsigns.nvim
        ├── coding.lua       # blink.cmp (LSP/path/buffer), mini.pairs
        └── lsp.lua          # nvim-treesitter (systems/infra parsers), mason, mason-lspconfig, lspconfig, conform
```

---

## Plugins (13)

| Module       | Plugin                            | Load Trigger                   | Purpose                                                                                                     |
| :----------- | :-------------------------------- | :----------------------------- | :---------------------------------------------------------------------------------------------------------- |
| `lazy.lua`   | `folke/lazy.nvim`                 | Startup                        | Plugin manager                                                                                              |
| `ui.lua`     | `catppuccin/nvim`                 | Startup                        | Mocha colorscheme (`transparent_background = true`), `#89b4fa` float borders                                |
| `ui.lua`     | `nvim-tree/nvim-web-devicons`     | On demand                      | Filetype icons for tabline, statusline, and Snacks picker                                                   |
| `editor.lua` | `folke/snacks.nvim`               | Startup                        | Bigfile, quickfile, explorer, picker, terminal, bufdelete, indent, scope, words, statuscolumn, toggle, rename |
| `editor.lua` | `folke/which-key.nvim`            | `VeryLazy`                     | Keybinding popup (`preset = "helix"`) with live `Snacks.toggle` status icons                                |
| `editor.lua` | `lewis6991/gitsigns.nvim`         | `BufReadPost` / `BufNewFile`   | Gutter diff signs, hunk/buffer staging, line blame, statusline diff counts                                  |
| `coding.lua` | `saghen/blink.cmp`                | `InsertEnter` / LSP dep        | Fast Rust completion (`lsp`, `path`, `buffer`), ghost text, signature help                                  |
| `coding.lua` | `echasnovski/mini.pairs`          | `InsertEnter`                  | Auto-close brackets and quotes in insert mode                                                               |
| `lsp.lua`    | `nvim-treesitter/nvim-treesitter` | Startup (`main` branch)        | AST highlighting, folding, and indentation (19 systems/infra parsers)                                       |
| `lsp.lua`    | `mason-org/mason.nvim`            | `:Mason` / dep                 | Installer for LSP servers and formatters (`border = "rounded"`)                                             |
| `lsp.lua`    | `mason-org/mason-lspconfig.nvim`  | `BufReadPost` / `BufNewFile`   | Auto-enables LSP servers installed via Mason (`automatic_enable = true`)                                    |
| `lsp.lua`    | `neovim/nvim-lspconfig`           | `BufReadPost` / `BufNewFile`   | Default LSP server configs + `blink.cmp` capabilities (`vim.lsp.config`)                                    |
| `lsp.lua`    | `stevearc/conform.nvim`           | `BufWritePre` / `:ConformInfo` | External formatters (`<leader>cf`, `<leader>cF`, `<leader>uf`) with LSP fallback                            |

---

## Keybindings

`<leader>` is `<Space>`. Mappings are grouped into 5 prefixes (`f` Find, `g` Git, `c` Code & LSP, `x` Diagnostics & Quickfix, `u` UI & Toggles).

### Navigation, Motion, Buffers & Terminal

| Shortcut / Command                 | Action                                                                             |
| :--------------------------------- | :--------------------------------------------------------------------------------- |
| `<leader>e` / `:Lex` / `:Lexplore` | Toggle `Snacks.explorer` sidebar (`hidden`, `ignored`, `trash`, `<Tab>`+`m` move)  |
| `H` / `L`                          | Previous / next buffer (`:bd` / `:bdo` use `Snacks.bufdelete`)                     |
| `<leader>1..9`                     | Jump to buffer index on tabline                                                    |
| `<C-w>h/j/k/l` _(n/t)_             | Navigate Neovim splits and Tmux panes (Normal & Terminal modes)                    |
| `<C-Arrow>`                        | Resize active split                                                                |
| `<A-j>` / `<A-k>` _(n/x)_          | Move current line or visual selection down / up                                    |
| `j` / `k` _(n/x)_                  | Wrap-aware movement (`gj`/`gk` without count)                                      |
| `n` / `N` & `<C-d>` / `<C-u>`      | Search next/prev and half-page scroll centered                                     |
| `p` _(x)_                          | Paste over visual selection without overwriting yank register                      |
| `]]` / `[[`                        | Next / previous LSP word reference (`Snacks.words`)                                |
| `[i` / `]i` & `ii` / `ai`          | Jump to scope edge / select indent scope (`Snacks.scope`)                          |
| `<C-/>` _(n/t)_                    | Toggle floating terminal (`Snacks.terminal`; `<Esc><Esc>` exits terminal mode)     |

### Find & Symbols (`<leader>f`)

| Shortcut                       | Action                                         |
| :----------------------------- | :--------------------------------------------- |
| `<leader><space>`              | Smart frecency picker (`Snacks.picker.smart`)  |
| `<C-p>` / `<leader>ff`         | Find files (`hidden = true`)                   |
| `<leader>fg`                   | Live grep (`rg`, `hidden = true`)              |
| `<leader>fw` _(n/x)_           | Grep word or visual selection                  |
| `<leader>f/`                   | Search lines in current buffer                 |
| `<leader>fs` / `<leader>fS`    | Document / workspace LSP symbols               |

### Git (`<leader>g`)

| Shortcut                                   | Action                                                      |
| :----------------------------------------- | :---------------------------------------------------------- |
| `]h` / `[h`                                | Next / previous Git hunk                                    |
| `ih` _(o/x)_                               | Select Git hunk text object                                 |
| `<leader>gs` / `<leader>gD` / `<leader>gB` | Git status / diff hunks / branches (`Snacks.picker`)        |
| `<leader>gl` / `<leader>gf`                | Git repo log / file history (`Snacks.picker`)               |
| `<leader>ga` _(n/x)_ / `<leader>gA`        | Stage hunk (or selected lines) / Stage entire buffer        |
| `<leader>gu`                               | Undo last staged hunk                                       |
| `<leader>gr` _(n/x)_ / `<leader>gR`        | Reset hunk (or selected lines) / Reset entire buffer        |
| `<leader>gp` / `<leader>gb` / `<leader>gd` | Preview hunk / Full line blame / Diff current file          |

### Code, LSP & Formatting (`<leader>c` & `g*`)

| Shortcut                        | Action                                                                          |
| :------------------------------ | :------------------------------------------------------------------------------ |
| `gd` / `gr` / `gI` / `gy`       | Definitions / references / implementations / type definitions (`Snacks.picker`) |
| `K`                             | Hover documentation                                                             |
| `<leader>ca` _(n/x)_            | Code action                                                                     |
| `<leader>cr` / `<leader>cR`     | Rename symbol (LSP) / Rename file & update LSP imports (`Snacks.rename`)        |
| `<leader>cf` _(n/v)_            | Format document (`conform.nvim`, fallback to LSP)                               |
| `<leader>cF` / `:FormatProject` | Format all supported files in project (respects `.gitignore`, async CLI)        |
| `<leader>cL`                    | `:checkhealth vim.lsp`                                                          |
| `gcc` / `gc`                    | Built-in line / visual comment toggle                                           |

### Diagnostics & Quickfix (`<leader>x`)

| Shortcut                    | Action                                        |
| :-------------------------- | :-------------------------------------------- |
| `[d` / `]d`                 | Previous / next diagnostic (built-in)         |
| `[e` / `]e`                 | Previous / next error                         |
| `[q` / `]q`                 | Previous / next quickfix entry                |
| `<leader>xx` / `<leader>xd` | Workspace / buffer diagnostics picker         |
| `<leader>xl`                | Open diagnostic float for current line        |
| `<leader>xq`                | Quickfix list (`Snacks.picker.qflist`)        |

### UI & Toggles (`<leader>u`)

Powered by `Snacks.toggle` with live status icons in `which-key`:

| Shortcut                    | Action                                                         |
| :-------------------------- | :------------------------------------------------------------- |
| `<leader>uf`                | Toggle format-on-save (`vim.g.autoformat`, statusline `󰉼 FMT`) |
| `<leader>uh`                | Toggle LSP inlay hints (statusline `󰅴 IH`)                     |
| `<leader>ud`                | Toggle diagnostics                                             |
| `<leader>uw` / `<leader>ur` | Toggle line wrap / relative line numbers                       |
| `<leader>ug`                | Toggle indent guides                                           |
| `<leader>un`                | Notification history (`Snacks.picker.notifications`)           |

---

## System Dependencies

```bash
chmod +x install-deps.sh && ./install-deps.sh
```

Required tools: `neovim` (>= 0.11), `git`, `ripgrep`, `fd`, `curl`, `unzip`, `tree-sitter-cli`, and `wl-clipboard` or `xclip`.
