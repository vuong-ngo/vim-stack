# Vim Stack

<p align="center">
  <img src="assets/banner.svg" alt="Vim Stack Banner" width="900" style="max-width: 100%; border-radius: 12px;" />
</p>

Editor configurations for **Vim** ([`vim/`](vim/)), **Neovim** ([`nvim/`](nvim/)), and **JetBrains IdeaVim** ([`ideavim/`](ideavim/)) with shared keybindings, Catppuccin Mocha highlights, and transparent terminal backgrounds (`bg=NONE`).

- **Vim (`vim/.vimrc`)**: Single-file Vimscript configuration without external plugins, intended for SSH sessions, containers, and minimal environments.
- **Neovim (`nvim/`)**: Modular Lua configuration built on `lazy.nvim` (15 plugins) with `snacks.nvim`, `blink.cmp`, `nvim-treesitter`, `mason.nvim`, `nvim-lspconfig`, and `conform.nvim`.
- **IdeaVim (`ideavim/.ideavimrc`)**: Equivalent mappings for JetBrains IDEs.

---

## Repository Structure

```text
vim-stack/
├── vim/
│   ├── .vimrc              # Standalone Vim 8.2+ configuration
│   └── README.md           # Vim reference and setup
├── nvim/
│   ├── init.lua            # Entry point
│   ├── install-deps.sh     # OS dependency installer
│   ├── lua/config/         # options, lazy, autocmds, keymaps, tmux, tabline, statusline
│   ├── lua/plugins/        # ui, editor, coding, lsp
│   └── README.md           # Neovim reference and setup
├── ideavim/
│   ├── .ideavimrc          # JetBrains IdeaVim configuration
│   └── README.md           # IdeaVim action mappings
├── assets/                 # Banner and architecture SVGs
└── CONTRIBUTING.md         # Sync contract and testing steps
```

---

## Keybinding Parity

`<leader>` is `<Space>` across all three configurations. Core Vim motions (`j`, `k`, `<`, `>`, `s`, `S`, `f`, `t`, `gi`) remain unchanged; `H` and `L` cycle buffers/tabs.

| Shortcut                    |      Mode       | Vim                               | Neovim                                   | IdeaVim                   | Action                                   |
| :-------------------------- | :-------------: | :-------------------------------- | :--------------------------------------- | :------------------------ | :--------------------------------------- |
| `H` / `L`                   |     Normal      | `SmartBufferPrev/Next()`          | `:bprevious` / `:bnext`                  | `PreviousTab` / `NextTab` | Previous / next buffer or tab            |
| `<leader>1..9`              |     Normal      | `SmartBufferGoto(1..9)`           | `tabline.goto_index(1..9)`               | —                         | Jump to buffer index on tabline          |
| `<C-w>h/j/k/l`              |     Normal      | Split + Tmux edge bridge          | Split + Tmux edge bridge                 | Split nav                 | Navigate splits and Tmux panes           |
| `<leader>e` / `:Lex`        |  Normal / Cmd   | `:Lex` / `:Lexplore` (Netrw)      | `<leader>e` / `:Lex` (`Snacks.explorer`) | Project window            | Toggle file explorer                     |
| `<C-p>` / `<leader>ff`      |     Normal      | `:find`                           | `Snacks.picker.files()`                  | `GotoFile`                | Find files                               |
| `<leader>fb`                |     Normal      | `:ls` / `:b`                      | `Snacks.picker.buffers()`                | `Switcher`                | Open buffers                             |
| `<leader>fg`                |     Normal      | `:grep` (`rg`)                    | `Snacks.picker.grep()`                   | `FindInPath`              | Search text in workspace                 |
| `gcc` / `gc`                | Normal / Visual | `ToggleCommentNative()`           | Built-in `gcc` / `gc`                    | `set commentary`          | Toggle comments                          |
| `<leader>cf`                |     Normal      | `FormatDocumentNative()` (`gg=G`) | `conform.format()`                       | `ReformatCode`            | Format document                          |
| `<leader>ca`                |     Normal      | —                                 | `vim.lsp.buf.code_action()`              | `ShowIntentionActions`    | Code actions                             |
| `<leader>cr` / `<leader>rn` |     Normal      | —                                 | `vim.lsp.buf.rename()` (`cr`)            | `RenameElement` (`rn`)    | Rename symbol                            |
| `gd` / `gr` / `gI`          |     Normal      | `:tag` / search                   | `Snacks.picker.lsp_*`                    | Goto / FindUsages         | Definition / references / implementation |
| `K`                         |     Normal      | `keywordprg`                      | `vim.lsp.buf.hover()`                    | `QuickJavaDoc`            | Hover documentation                      |
| `[d` / `]d`                 |     Normal      | —                                 | Built-in `vim.diagnostic.jump()`         | `GotoPrevious/NextError`  | Previous / next diagnostic               |
| `<Esc>`                     |     Normal      | `:nohlsearch`                     | `:nohlsearch`                            | `:nohlsearch`             | Clear search highlight                   |

---

## Shared Defaults

- **Line numbers:** Absolute (`number`, `norelativenumber`).
- **Clipboard:** Synced locally (`unnamedplus`), disabled over `$SSH_CONNECTION`.
- **Indentation:** 4 spaces (`expandtab`, `tabstop=4`, `shiftwidth=4`, `shiftround`), `.editorconfig` enabled in Neovim.
- **Search:** `ignorecase`, `smartcase`, `incsearch`, `hlsearch`.
- **UI:** Transparent background (`bg=NONE`), Catppuccin Mocha palette, `CursorLine` `#1e2030`, transparent statusline and buffer tabline (`◆` mode indicator, `●` modified marker, `Ln X, Col Y` position).
- **Files:** `noswapfile`, `nobackup`, `undofile`, `autoread`, `confirm`, `nospell`.

---

## Installation

### Vim

```bash
cp vim/.vimrc ~/.vimrc
```

### Neovim

```bash
mv ~/.config/nvim ~/.config/nvim.bak 2>/dev/null || true
cp -r nvim ~/.config/nvim
cd ~/.config/nvim && chmod +x install-deps.sh && ./install-deps.sh
nvim
```

### IdeaVim

```bash
cp ideavim/.ideavimrc ~/.ideavimrc
```

---

## Requirements

- **Vim:** 8.2+ with `+termguicolors` and `+clipboard`.
- **Neovim:** 0.11+ (tested on 0.13.0) with `git`, `ripgrep`, `fd`, `curl`, `unzip`, `tree-sitter-cli`, and a clipboard utility (`wl-clipboard` or `xclip`).
- **Font:** Nerd Font (e.g., JetBrainsMono Nerd Font) for statusline/tabline/picker glyphs.
