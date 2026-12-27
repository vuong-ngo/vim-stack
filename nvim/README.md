# Neovim Configuration

Neovim 0.11+ configuration managed with `lazy.nvim` (13 plugins, lazy-loaded by default), transparent Catppuccin Mocha theme, and native tabline/statusline.

---

## Structure

```text
~/.config/nvim/
├── init.lua                 # Leader keys and module load order
├── install-deps.sh          # Runtime dependency installer
├── lazy-lock.json           # Pinned plugin versions
├── README.md                # Configuration reference
└── lua/
    ├── config/
    │   ├── lazy.lua         # lazy.nvim bootstrap and plugin loader
    │   ├── options.lua      # Editor options, indentation, folding, diagnostics
    │   ├── keymaps.lua      # Keymaps and commands (:Lex, :Bd, :Bdo, :Dashboard)
    │   ├── tmux.lua         # <C-w>h/j/k/l split/pane navigation and <C-Arrow> resize
    │   ├── tabline.lua      # Native buffer tabline (cwd, icons, diagnostics, click support)
    │   ├── statusline.lua   # Native global statusline (mode, Git, file, LSP, position)
    │   ├── dashboard.lua    # Start screen (3D outlined logo, metadata, quick actions)
    │   └── autocmds.lua     # Yank highlight, autoreload, cursor restore, auto-mkdir
    └── plugins/
        ├── ui.lua           # catppuccin, nvim-web-devicons
        ├── editor.lua       # snacks.nvim, which-key.nvim, gitsigns.nvim
        ├── coding.lua       # blink.cmp, mini.pairs
        └── lsp.lua          # nvim-treesitter, mason, mason-lspconfig, nvim-lspconfig, conform
```

---

## Plugins (13)

| Module       | Plugin                            | Load Trigger                   | Role                                                                                      |
| :----------- | :-------------------------------- | :----------------------------- | :---------------------------------------------------------------------------------------- |
| `lazy.lua`   | `folke/lazy.nvim`                 | Startup                        | Plugin manager                                                                            |
| `ui.lua`     | `catppuccin/nvim`                 | Startup                        | Catppuccin Mocha colorscheme (`bg = NONE`)                                                |
| `ui.lua`     | `nvim-tree/nvim-web-devicons`     | On demand                      | Filetype icons for tabline, statusline, and picker                                        |
| `editor.lua` | `folke/snacks.nvim`               | Startup                        | Dashboard, explorer, picker, terminal, bufdelete, indent, scope, words, statuscolumn, UI  |
| `editor.lua` | `folke/which-key.nvim`            | `VeryLazy`                     | Keybinding popup with toggle state indicators                                             |
| `editor.lua` | `lewis6991/gitsigns.nvim`         | `BufReadPost` / `BufNewFile`   | Gutter diff signs, hunk actions, and line blame                                           |
| `coding.lua` | `saghen/blink.cmp`                | `InsertEnter` / LSP dep        | Completion (`lsp`, `path`, `buffer`), ghost text, signature help                          |
| `coding.lua` | `echasnovski/mini.pairs`          | `InsertEnter`                  | Auto-close brackets and quotes in insert mode                                             |
| `lsp.lua`    | `nvim-treesitter/nvim-treesitter` | Startup (`main` branch)        | Syntax highlighting, folding, and indentation                                             |
| `lsp.lua`    | `mason-org/mason.nvim`            | `:Mason` / dep                 | Package installer for LSP servers and formatters                                          |
| `lsp.lua`    | `mason-org/mason-lspconfig.nvim`  | `BufReadPost` / `BufNewFile`   | Auto-enables LSP servers installed via `:Mason`                                           |
| `lsp.lua`    | `neovim/nvim-lspconfig`           | `BufReadPost` / `BufNewFile`   | LSP server configs and completion capabilities                                            |
| `lsp.lua`    | `stevearc/conform.nvim`           | `BufWritePre` / `:ConformInfo` | External formatters (`<leader>cf`, `<leader>cF`, `<leader>uf`) with LSP fallback          |

---

## Keybindings

`<leader>` is `<Space>`. Leader mappings are organized into 5 groups: `f` (Find), `g` (Git), `c` (Code & LSP), `x` (Diagnostics & Quickfix), and `u` (UI & Toggles).

### Navigation, Editing & Buffers

| Key / Command                      | Action                                                       |
| :--------------------------------- | :----------------------------------------------------------- |
| `<leader>e` / `:Lex` / `:Lexplore` | Toggle file explorer sidebar (`hidden`, `ignored`, `trash`)  |
| `H` / `L`                          | Previous / next buffer                                       |
| `<leader>1..9`                     | Jump to buffer by tabline index                              |
| `:bd [buf]` / `:bdo`               | Delete current/target or other buffers without breaking layout |
| `<C-w>h/j/k/l` _(n/t)_             | Move across Neovim splits and Tmux panes                     |
| `<C-Arrow>`                        | Resize active split                                          |
| `<A-j>` / `<A-k>` _(n/x)_          | Move line or visual selection down / up                      |
| `j` / `k` _(n/x)_                  | Wrap-aware vertical movement                                 |
| `n` / `N`, `<C-d>` / `<C-u>`       | Search next/prev and half-page scroll centered               |
| `p` _(x)_                          | Paste over selection without replacing yank register         |
| `]]` / `[[`                        | Next / previous LSP word reference                           |
| `[i` / `]i`, `ii` / `ai`           | Jump to or select indent scope                               |
| `<C-/>` _(n/t)_                    | Toggle bottom terminal (`<Esc><Esc>` exits terminal mode)    |

### Find & Symbols (`<leader>f`)

| Key                        | Action                        |
| :------------------------- | :---------------------------- |
| `<leader><space>`          | Smart file picker             |
| `<C-p>` / `<leader>ff`     | Find files (`hidden = true`)  |
| `<leader>fg`               | Live grep (`rg`)              |
| `<leader>fw` _(n/x)_       | Grep word or visual selection |
| `<leader>f/`               | Search lines in buffer        |
| `<leader>fs` / `<leader>fS`| Document / workspace symbols      |
| `<leader>fk`               | Search all keymaps                |
| `<leader>?`                | Open bottom-right Which-Key popup |

### Git (`<leader>g`)

| Key                                        | Action                                          |
| :----------------------------------------- | :---------------------------------------------- |
| `]h` / `[h`                                | Next / previous hunk                            |
| `ih` _(o/x)_                               | Select hunk text object                         |
| `<leader>gs` / `<leader>gD` / `<leader>gB` | Git status / diff hunks / branches              |
| `<leader>gl` / `<leader>gf`                | Repo commit log / current file history          |
| `<leader>ga` _(n/x)_ / `<leader>gA`        | Stage hunk or selection / stage entire buffer   |
| `<leader>gu`                               | Undo last staged hunk                           |
| `<leader>gr` _(n/x)_ / `<leader>gR`        | Reset hunk or selection / reset entire buffer   |
| `<leader>gp` / `<leader>gb` / `<leader>gd` | Preview hunk / line blame / diff current file   |

### Code, LSP & Formatting (`<leader>c` & `g*`)

| Key                             | Action                                                       |
| :------------------------------ | :----------------------------------------------------------- |
| `gd` / `gr` / `gI` / `gy`       | Definitions / references / implementations / type definitions|
| `K`                             | LSP hover (falls back to built-in keyword help)              |
| `<leader>ca` _(n/x)_            | Code action                                                  |
| `<leader>cr` / `<leader>cR`     | Rename symbol / rename file with LSP import updates          |
| `<leader>cf` _(n/x)_            | Format buffer (`conform.nvim`, LSP fallback)                 |
| `<leader>cF` / `:FormatProject` | Format all supported files in project (respects `.gitignore`)|
| `<leader>cL`                    | `:checkhealth vim.lsp`                                       |
| `gcc` / `gc`                    | Toggle line / selection comment                              |

### Diagnostics & Quickfix (`<leader>x`)

| Key                         | Action                                |
| :-------------------------- | :------------------------------------ |
| `[d` / `]d`                 | Previous / next diagnostic            |
| `[e` / `]e`                 | Previous / next error                 |
| `[q` / `]q`                 | Previous / next quickfix item         |
| `<leader>xx` / `<leader>xd` | Workspace / buffer diagnostics picker |
| `<leader>xl`                | Line diagnostic float                 |
| `<leader>xq`                | Quickfix list picker                  |

### UI & Toggles (`<leader>u`)

| Key                         | Action                                    |
| :-------------------------- | :---------------------------------------- |
| `<leader>uf`                | Toggle format-on-save (`vim.g.autoformat`)|
| `<leader>uh`                | Toggle LSP inlay hints                    |
| `<leader>ud`                | Toggle diagnostics                        |
| `<leader>uw` / `<leader>ur` | Toggle line wrap / relative line numbers  |
| `<leader>ug`                | Toggle indent guides                      |
| `<leader>un`                | Notification history                      |
| `<leader>uD` / `:Dashboard` | Open start screen overview                |

---

## Dependencies

```bash
chmod +x install-deps.sh && ./install-deps.sh
```

Required tools: `neovim` (>= 0.11), `git`, `ripgrep`, `fd`, `curl`, `unzip`, `tree-sitter-cli`, and `wl-clipboard` or `xclip`. Install language servers and formatters on demand via `:Mason`.
