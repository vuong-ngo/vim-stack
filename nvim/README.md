# 🌌 Neovim Configuration Stack

A clean, modular, and lightweight Neovim setup built directly on **Neovim 0.10+** and **`lazy.nvim`** (without LazyVim distribution overhead). Designed with domain-driven plugin isolation, instant responsiveness, and zero bloated defaults.

---

## 📑 Table of Contents

- [Architecture &amp; Directory Structure](#-architecture--directory-structure)
- [Plugin Ecosystem &amp; Roles](#-plugin-ecosystem--roles)
- [Specialized Features](#-specialized-features)
  - [1. Code &amp; Document Formatting](#1-code--document-formatting)
  - [2. Seamless Terminal Transparency](#2-seamless-terminal-transparency)
- [Keybindings Reference](#-keybindings-reference)
- [System Requirements &amp; Installation](#-system-requirements--installation)
- [Lightweight Design Rationale](#-lightweight-design-rationale)

---

## 🌟 Key Highlights

- **Domain-Driven Architecture:** Clean separation of concerns across 4 functional domains (`ui`, `editor`, `coding`, `lsp`).
- **Zero Distribution Overhead:** Loads only explicitly declared plugins directly via `lazy.nvim` (`defaults.lazy = true`), eliminating dozens of unused default plugins.
- **Safe Big File Handling:** Integrated `Snacks.bigfile` prevents Neovim from freezing when opening massive files.
- **Global Spell Check Disabled:** Clean, distraction-free editing without red squiggly underlines.

---

## 🏗️ Architecture & Directory Structure

All plugin specifications reside strictly within `lua/plugins/` for automatic discovery by `lazy.nvim`. Core editor defaults and key mappings are segregated under `lua/config/`.

```text
~/.config/nvim/
├── init.lua                 # Main startup entry point (loads options, lazy.nvim, autocmds, keymaps)
├── install-deps.sh          # Idempotent dependency installer for Linux/macOS
├── README.md                # Comprehensive documentation
└── lua/
    ├── config/              # Core Neovim configuration
    │   ├── lazy.lua         # Plugin manager bootstrap (lazy.nvim)
    │   ├── options.lua      # Global settings (4-space indent, absolute line numbers, clipboard)
    │   ├── keymaps.lua      # Core shortcuts (explorer, pickers, buffers, LSP, format, toggles)
    │   ├── tmux.lua         # Zero-plugin Neovim <-> Tmux bridge (Ctrl+w hjkl nav, split resize, Tmux runner)
    │   ├── tabline.lua      # Zero-plugin native buffer tabline (Catppuccin + devicons + diagnostics + 1..9 jump)
    │   └── autocmds.lua     # Automated event handlers (auto-reload, cursor restore, no-spell)
    └── plugins/             # Domain-specific plugin modules
        ├── ui.lua           # Theme (Catppuccin Mocha), Lualine statusline, Color Highlighting
        ├── editor.lua       # Snacks suite, Which-Key, GitSigns, Grug-Far, Diffview, Todo-Comments
        ├── coding.lua       # Blink.cmp, Mini.pairs, Mini.ai, Nvim-Surround, TS-Autotag
        └── lsp.lua          # Treesitter + Context, Mason + LSPConfig, Conform, Nvim-Lint
```

---

## 🧩 Plugin Ecosystem & Roles

| Domain           | Plugin                      | Architectural Role & Capabilities                                                |
| :--------------- | :-------------------------- | :------------------------------------------------------------------------------- |
| **Theme & UI**   | `catppuccin/nvim`           | Pastel colorscheme with 100% transparent terminal background                     |
|                  | `nvim-lualine/lualine.nvim` | Bottom status bar with active LSP display and graphite styling                   |
|                  | `nvim-highlight-colors`     | Real-time inline color code highlighter (HEX, RGB, HSL, CSS vars)                |
| **Workspace**    | `folke/snacks.nvim`         | Dashboard, file explorer, smart/fuzzy pickers, undo tree, floating terminal, bigfile |
|                  | `folke/which-key.nvim`      | Keyboard shortcut popup guide                                                    |
|                  | `lewis6991/gitsigns.nvim`   | In-editor Git gutter status indicators, line blame, and hunk preview             |
|                  | `MagicDuck/grug-far.nvim`   | Project-wide ripgrep search & replace with live preview (`<leader>sr`)           |
|                  | `sindrets/diffview.nvim`    | Full multi-file Git diff, 3-way merge conflict tool, and file/repo history       |
|                  | `folke/todo-comments.nvim`  | Highlights & searches `TODO`/`FIXME`/`HACK`/`NOTE` comments (`<leader>ft`)       |
| **Coding**       | `saghen/blink.cmp`          | Blazing-fast Rust-backed autocomplete engine with ghost text                     |
|                  | `echasnovski/mini.pairs`    | Auto-close brackets, parentheses, and quotes                                     |
|                  | `echasnovski/mini.ai`       | Enhanced `a`/`i` textobjects (quotes, brackets, arguments, function calls)       |
|                  | `kylechui/nvim-surround`    | Surround editing (`ys`/`cs`/`ds`/`S`) while preserving pure Vim `s`/`S`          |
|                  | `windwp/nvim-ts-autotag`    | Auto-close & auto-rename HTML / JSX / TSX / XML tags                             |
| **LSP & Syntax** | `nvim-treesitter`           | Abstract Syntax Tree highlighting & folding (25+ core language parsers)          |
|                  | `nvim-treesitter-context`   | Sticky function/class context header when scrolling long files (`<leader>uc`)    |
|                  | `mason.nvim`                | In-editor package manager for language servers, linters, formatters (`:Mason`)   |
|                  | `mason-lspconfig.nvim`      | Bridges installed Mason language servers directly to Neovim LSP                  |
|                  | `neovim/nvim-lspconfig`     | Native LSP server configurations with `blink.cmp` capabilities                   |
|                  | `folke/lazydev.nvim`        | Lua API type definitions and completion for Neovim config editing                |
| **Format & Lint**| `stevearc/conform.nvim`     | Format via `<leader>cf` + optional Format-on-Save toggle (`<leader>uf`)          |
|                  | `mfussenegger/nvim-lint`    | Async background linting (auto-runs installed linters like `ruff`/`shellcheck`)  |

---

## 🔍 Specialized Features

### 1. Code & Document Formatting

Formatting is managed by `stevearc/conform.nvim` configured directly in `lua/plugins/lsp.lua`:

- **On-Demand Formatting Only:** Press `<leader>cf` in normal or visual mode to format explicitly (falls back to LSP formatting when no external formatter is installed). Saving files (`:w`) never alters spacing unexpectedly.
- **Mason-First Formatters (Zero Bridge Plugins):** Install any formatter via `:Mason` and `conform.nvim` picks it up automatically via Mason's `PATH` using smart fallback chains (`biome`/`prettierd`/`prettier`, `ruff_format`/`black`, `gofumpt`/`gofmt`, `stylua`, `shfmt`, `rustfmt`, `clang-format`, `taplo`, `sqlfluff`). Inspect active formatters anytime with `:ConformInfo`.
- **Project Consistency (.editorconfig):** Strictly respects `.editorconfig`, filetype standards (tabs for Go/Makefile, 2-space for YAML/HTML), and project formatter configs (`.prettierrc`, `pyproject.toml`, `stylua.toml`).

### 2. Seamless Terminal Transparency

Configured in `lua/plugins/ui.lua` via `catppuccin/nvim`:

- `transparent_background = true` ensures Neovim inherits your terminal emulator's true background and opacity settings.
- Custom highlights normalize floating windows, popup menus, and statuslines to match the terminal palette.
- Eliminates visual banding between file explorer sidebar, active editor buffers, and popups.

---

## ⌨️ Keybindings Reference

All custom shortcuts use `<Space>` as `<leader>` and are organized into **7 cohesive groups** (`c` Code & LSP, `f` Find & Symbols, `g` Git & Diff, `s` Search & Replace, `t` Tmux & Runner, `u` UI & Toggles, `x` Diagnostics) plus `<leader>e` / `:Lexplore` / `:Lex` Explorer, `<leader><space>` Smart Find, and `<leader>1..9` direct tabline buffer jumps.

### Navigation, Explorer & Find (`<leader>e`, `:Lex`, `<leader>f`, `<leader>s`)

| Shortcut / Command | Action                                                   |
| :----------------- | :------------------------------------------------------- |
| `<leader>e` / `:Lex` / `:Lexplore` | Toggle `Snacks.explorer` sidebar (`r` rename/move, optional dir arg) |
| `H` / `L`         | Switch to previous / next buffer (`:bd` / `:bdo` delete) |
| `<leader>1..9`    | Jump directly to numbered buffer on Native Tabline       |
| `<C-w>h/j/k/l`    | Seamless navigation across Neovim splits & Tmux panes    |
| `<C-Arrow>`       | Resize active Neovim split                               |
| `<leader><space>` | Smart frecency file finder (buffers + recent + files)    |
| `<C-p>` / `<leader>ff` | Fuzzy find files                                    |
| `<leader>fg`      | Live text search across workspace (ripgrep)              |
| `<leader>fw`      | Search word / visual selection under cursor              |
| `<leader>sr` _(n/x)_ | Workspace Search & Replace (`grug-far`, current ext / selection) |
| `<leader>sR`      | Workspace Search & Replace (all files)                   |
| `<leader>fr`      | Browse recent files                                      |
| `<leader>fb`      | Browse open buffers                                      |
| `<leader>fs` / `fS` | Document / Workspace Symbols outline                   |
| `<leader>ft`      | Search `TODO` / `FIXME` / `HACK` comments (`]t`/`[t`)    |
| `<leader>fm` / `f"` | Browse Marks / Registers (Yank History)               |
| `<leader>fu`      | Visual Undo History Tree                                 |
| `<leader>fh` / `fk` / `fR` | Help pages / Keymaps / Resume last picker       |

### Code & LSP (`<leader>c`)

| Shortcut             | Action                         |
| :------------------- | :----------------------------- |
| `gd`                 | Jump to definition             |
| `gr`                 | Find references across project |
| `gI`                 | Jump to implementation         |
| `gy`                 | Jump to type definition        |
| `K`                  | Hover documentation            |
| `<leader>ca` _(n/x)_ | Trigger code actions           |
| `<leader>cr`         | Rename symbol workspace-wide   |
| `<leader>cf` _(n/v)_ | Format current document        |
| `<leader>cL`         | LSP Health & attached clients  |

### Diagnostics & Quickfix (`<leader>x`)

| Shortcut     | Action                                |
| :----------- | :------------------------------------ |
| `[d` / `]d`  | Jump to previous / next diagnostic    |
| `[e` / `]e`  | Jump to previous / next error         |
| `[q` / `]q`  | Jump to previous / next quickfix item |
| `<leader>xx` | Workspace diagnostics picker          |
| `<leader>xd` | Current buffer diagnostics picker     |
| `<leader>xl` | Open floating line diagnostic details |

### Git (`<leader>g`)

| Shortcut            | Action                                     |
| :------------------ | :----------------------------------------- |
| `]h` / `[h`         | Jump to next / previous hunk               |
| `<leader>ga` _(n/v)_| Stage hunk / selected lines                |
| `<leader>gu`        | Undo last staged hunk                      |
| `<leader>gr` _(n/v)_| Reset hunk / selected lines                |
| `<leader>gb`        | Show full Git blame for line               |
| `<leader>gp`        | Preview Git hunk diff                      |
| `<leader>gd`        | Side-by-side Git diff of current file      |
| `<leader>gs`        | Git status picker (`Snacks.picker`)        |
| `<leader>gl`        | Git commit log picker (`Snacks.picker`)    |
| `<leader>gD`        | Git diff hunks picker (`Snacks.picker`)    |
| `<leader>gB`        | Git branches picker (`Snacks.picker`)      |
| `<leader>gv`        | Open Diffview (multi-file diff / 3-way merge) |
| `<leader>gh` / `gH` | Diffview file history / repo history       |
| `<leader>gq`        | Close Diffview                             |
| `ih` _(o/x)_        | Select Git hunk text object (`vih`/`dih`)  |

### Tmux & Runner (`<leader>t`)

| Shortcut             | Action                                                   |
| :------------------- | :------------------------------------------------------- |
| `<leader>tt`         | Focus or auto-create 28% bottom companion Tmux pane      |
| `<leader>tr`         | Prompt & run command in companion Tmux pane              |
| `<leader>tl`         | Re-run last Tmux command immediately                     |
| `<leader>ts` _(n/x)_ | Send current line / visual selection to Tmux pane (REPL) |
| `<leader>tz`         | Toggle Tmux pane zoom directly from Neovim               |

### UI & Toggles (`<leader>u`)

| Shortcut     | Action                                                   |
| :----------- | :------------------------------------------------------- |
| `<leader>uf` | Toggle Format-on-Save (`conform.nvim`, shows `FMT` badge)|
| `<leader>uc` | Toggle sticky Treesitter function/class context header   |
| `<leader>uh` | Toggle LSP inlay type & parameter hints                  |
| `<leader>uz` | Toggle Zen Mode (`Snacks.zen`)                           |
| `<leader>.`  | Toggle Scratch Buffer (`Snacks.scratch`)                 |
| `<leader>S`  | Select / Browse Scratch Buffers (`Snacks.scratch.select`)|
| `<leader>un` | Show notification history (`Snacks.notifier`)            |
| `<C-/>`      | Toggle floating integrated terminal                      |
| `<Esc><Esc>` | Exit terminal mode to normal mode (in `Snacks.terminal`) |

### Comments (Built-in)

| Shortcut        | Action                           |
| :-------------- | :------------------------------- |
| `gcc`           | Toggle line comment              |
| `gc` _(visual)_ | Toggle comment on selected block |

---

## 📦 System Requirements & Installation

Run `./install-deps.sh` to install all underlying system runtimes automatically:

```bash
chmod +x install-deps.sh
./install-deps.sh
```

**Required packages:**

- `neovim` (0.10.0 or higher)
- `git` (for Lazy.nvim plugin cloning)
- `ripgrep` (for ultra-fast file/text searching)
- `fd` (for directory/file discovery)
- `curl` (for plugin and release downloads)
- `unzip` (for archive extraction)
- `wl-clipboard` / `xclip` (for system clipboard synchronization)

---

## 🛡️ Lightweight Design Rationale

1. **No LazyVim Distro Bloat:** Uses pure `lazy.nvim` directly instead of importing `LazyVim/LazyVim`, eliminating unused defaults (`tokyonight`, `persistence`, `nvim-lint`, `flash`, `mini.comment`, etc.) without needing a `disabled.lua` override file.
2. **Native Neovim Features First:** Relies on Neovim 0.10+ built-in `gc`/`gcc` commenting, built-in `[d`/`]d` diagnostic navigation, and native `vim.lsp.config` on Neovim 0.11+.
3. **Pure Vim Motions Preserved:** Standard motions (`j`, `k`, `]]`, `[[`, `s`, `S`, `f`, `F`, `t`, `T`, `gi`) remain untouched across Vim, Neovim, and IdeaVim (only `H`/`L` are mapped to buffer cycling across all three).
