# Vim Configuration

Standalone `.vimrc` for Vim 8.2+ using built-in Vimscript features with no external plugins.

---

## Installation

Copy or symlink `.vimrc` to `$HOME`:

```bash
cp .vimrc ~/.vimrc
# or
ln -sf "$(pwd)/.vimrc" ~/.vimrc
```

---

## Keybindings

`<leader>` is `<Space>`. Standard Vim motions (`j`, `k`, `dd`, `x`, `p`, `s`, `S`, `f`, `t`) are unchanged.

### Explorer, Buffers & Splits

| Shortcut / Command   |  Mode   | Action                                                              |
| :------------------- | :-----: | :------------------------------------------------------------------ |
| `:Lexplore` / `:Lex` | Command | Toggle Netrw tree sidebar (`banner=0`, `liststyle=3`, `winsize=25`) |
| `H` / `L`            | Normal  | Previous / next listed buffer                                       |
| `<leader>1..9`       | Normal  | Jump to buffer index on tabline                                     |
| `<C-w>h/j/k/l`       | Normal  | Navigate Vim splits; crosses into Tmux panes at window edges        |
| `<` / `>`            | Visual  | Outdent / indent and reselect visual range                          |

### Formatting & Commenting

| Shortcut     |  Mode  | Action                                                              |
| :----------- | :----: | :------------------------------------------------------------------ |
| `<leader>cf` | Normal | Re-indent document (`gg=G`) while preserving cursor and window view |
| `gcc`        | Normal | Toggle comment on current line (skips blank lines)                  |
| `gc`         | Visual | Toggle comment on selected lines (skips blank lines)                |

Comment syntax mapping covers `//` (C, C++, C#, Java, JS/JSX, TS/TSX, PHP, SCSS, JSONC, Go, Rust, Dart, Kotlin, Swift, Scala), `--` (Lua, SQL, Haskell), `"` (Vim), `<!-- -->` (HTML, XML), `/* */` (CSS), and `#` (default: Python, Bash, YAML, TOML, etc.).

### Search, Quickfix & Terminal

| Shortcut / Command          |   Mode   | Action                                                                |
| :-------------------------- | :------: | :-------------------------------------------------------------------- |
| `<Esc>`                     |  Normal  | Clear search highlight (`:nohlsearch`)                                |
| `[q` / `]q`                 |  Normal  | Previous / next quickfix item                                         |
| `<leader>qo` / `<leader>qc` |  Normal  | Open / close quickfix window (`q` or `<Esc>` also closes `help`/`qf`) |
| `:grep <pattern>`           | Command  | Uses `rg --vimgrep --smart-case` when `rg` is available               |
| `<Esc><Esc>`                | Terminal | Exit terminal mode to Normal mode                                     |

---

## Configuration Summary

- **UI & Colors:** Pure ASCII symbols (safe on TTY/SSH without Nerd Fonts), Catppuccin Mocha palette with `bg=NONE`, `termguicolors`, `fillchars` using `vert:|` and explicit spaces for `stl`/`stlnc`, `listchars` (`tab:> `, `trail:.`, `extends:>`, `precedes:<`, `nbsp:_`), `CursorLine` `#1e2030`, and `VertSplit` `#6c7086`.
- **Statusline (`RenderStatusLine()`):** Active window displays `<MODE>` (per-mode highlight), relative filename (basename on narrow splits `< 85` cols), `*` modified, `[RO]` readonly, `%<` truncation after filename, filetype, encoding/EOL (highlighted on non-UTF-8 or non-LF; shown when width `>= 95`), and `Ln X, Col Y` (`X:Y` when width `< 70`). Inactive splits show muted filename, flags, and `l:c`.
- **Tabline (`BufferTabLine()`):** Lists valid buffers with 1-based index, `*` modified indicator, click switching (`statusline_click`), and right-aligned `cur/total` counter.
- **Files & Autocommands:** Persistent undo in `~/.vim/undodir`, `noswapfile`/`nobackup`/`nowritebackup`, `autoread` via `checktime`, cursor restore on `BufReadPost`, auto-create parent directories on `BufWritePre`, split rebalance on `VimResized`, `formatoptions-=ro`, and `nowrap` for Markdown.
