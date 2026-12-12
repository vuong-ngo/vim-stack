# Minimal Vim Configuration (Zero Plugins)

A lightweight, distraction-free `.vimrc` built entirely from Vim's built-in features — zero plugin manager, zero third-party plugins. Designed for instant boot times on remote servers, SSH sessions, containers, and minimal environments, while sharing identical muscle memory and visual styling with Neovim and Tmux.

---

## Quick Installation

Copy `.vimrc` to your home directory:

```bash
cp .vimrc ~/.vimrc
```

Or symlink it:

```bash
ln -sf "$(pwd)/.vimrc" ~/.vimrc
```

---

## Leader Key

The **Space** bar is configured as `<leader>` (`let mapleader = " "`).

---

## Keybindings & Commands Reference

Pure Vim motions (`j`, `k`, `dd`, `x`, `p`, `s`, `S`, `f`, `t`) retain 100% vanilla behavior.

### Explorer, Buffers & Tmux Navigation

| Shortcut / Command | Mode | Action |
| :--- | :---: | :--- |
| `:Lexplore` / `:Lex` | Command | Toggle clean Netrw tree sidebar (`banner=0`, `liststyle=3`, `winsize=25`) |
| `H` / `L` | Normal | Switch to previous / next valid buffer |
| `<leader>1..9` | Normal | Jump directly to numbered buffer on Native Tabline |
| `<C-w>h/j/k/l` | Normal | Seamless navigation across Vim splits and Tmux panes (zero plugins) |
| `<` / `>` | Visual | Outdent / indent while keeping visual selection |

### Code Formatting & Commenting

| Shortcut | Mode | Action |
| :--- | :---: | :--- |
| `<leader>cf` | Normal | Format whole document (`gg=G`) and restore cursor/view |
| `gcc` | Normal | Toggle comment on current line (skips blank lines) |
| `gc` | Visual | Toggle comment on selected block (skips blank lines) |

*Language-aware comments for C, C++, C#, Java, JS/JSX, TS/TSX, Python, Go, Rust, Dart, Kotlin, Swift, Scala, PHP, CSS/SCSS, JSONC, Lua, SQL, Haskell, HTML, XML, Bash, and Vimscript.*

### Search, Quickfix & Terminal

| Shortcut | Mode | Action |
| :--- | :---: | :--- |
| `<Esc>` | Normal | Clear search highlight (`:nohlsearch`) |
| `[q` / `]q` | Normal | Jump to previous / next quickfix item |
| `<leader>qo` / `<leader>qc` | Normal | Open / close quickfix list window (`q` or `<Esc>` also closes `help`/`qf`) |
| `:grep <pattern>` | Command | Uses `rg --vimgrep --smart-case` automatically when `ripgrep` is installed |
| `<Esc><Esc>` | Terminal | Exit terminal mode to normal mode |

---

## Built-In Features & Settings

- **100% Transparent Catppuccin Mocha UI:** Terminal-matched transparent background (`bg=NONE`) across editor, Tabline (underlined active buffer, clear `o` unsaved marker, nothing shown when saved), and Statusline (clear mode label + `noshowmode`, full file metadata, no `│`/`|` divider noise) — synchronized 1-to-1 with Neovim and Tmux.
- **Zero-Plugin Tmux Bridge (`<C-w>h/j/k/l`):** Seamlessly crosses from Vim splits into neighboring Tmux panes when running inside Tmux.
- **Persistent Undo & No Swap Clutter:** Creates `~/.vim/undodir` automatically (`undofile`) with `noswapfile nobackup nowritebackup` and `confirm` on unsaved exit.
- **Neovim-Synced Ergonomics:** Auto-reload on focus (`checktime`), cursor restore (excluding `gitcommit`/`gitrebase`), auto-create missing parent dirs on save, auto-balance splits on resize, no auto-comment on `o`/`O`, unwrapped Markdown tables, and subtle whitespace markers (`listchars`).
