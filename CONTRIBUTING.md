# Contributing

This repository maintains synchronized configurations for **Vim** (`vim/`), **Neovim** (`nvim/`), and **IdeaVim** (`ideavim/`).

<p align="center">
  <img src="assets/architecture.svg" alt="Vim Stack Architecture" width="820" style="max-width: 100%; border-radius: 8px;" />
</p>

---

## Synchronization Contract

When adding, changing, or removing shared keybindings or UI conventions, update all applicable configs and documentation tables in the same commit:

- **Shared bindings:** `<leader>` = `<Space>`; keep vanilla Vim motions (`j`, `k`, `s`, `S`, `f`, `t`, `gi`) untouched; keep `H`/`L`, `<leader>1..9`, `<C-w>h/j/k/l`, `:Lex`/`<leader>e`, `gcc`/`gc`, `<leader>cf`, `<leader>ff`/`<C-p>`, and `<leader>fg` aligned.
- **UI conventions:** Catppuccin Mocha palette with transparent background (`bg=NONE`), `CursorLine` `#1e2030`, `#89b4fa` float borders, `◆` mode prefix in statusline, `●` modified marker, `Ln X, Col Y` cursor position, and `noshowmode` / `showmode = false`.
- **Docs to keep updated:** `README.md`, `vim/README.md`, `nvim/README.md`, `ideavim/README.md`.

---

## Structure

- **`vim/.vimrc`**: Standalone Vimscript configuration (no plugin manager): Catppuccin Mocha highlights, `RenderStatusLine()`, `BufferTabLine()`, `<C-w>h/j/k/l` Tmux navigation, `<leader>1..9`, Netrw `:Lex`, `rg` `:grep`, and `ToggleCommentNative()`.
- **`nvim/`**:
  - `init.lua`: Entry point loading `options`, `lazy`, `autocmds`, `keymaps`, `tmux`, `tabline`, and `statusline`.
  - `lua/config/`: Core modules (`lazy.lua`, `options.lua`, `keymaps.lua`, `autocmds.lua`, `tmux.lua`, `tabline.lua`, `statusline.lua`).
  - `lua/plugins/`: Four plugin spec modules (`ui.lua`, `editor.lua`, `coding.lua`, `lsp.lua`).
  - `install-deps.sh`: OS dependency installer.
- **`ideavim/.ideavimrc`**: JetBrains IdeaVim mappings.

---

## Verification

### Vim

```bash
vim -Nu vim/.vimrc -es -c 'echo RenderStatusLine()' -c 'echo BufferTabLine()' -c 'if !empty(v:errmsg) | cquit | endif' -c 'qa!'
```

### Neovim

```bash
cp -r nvim ~/.config/nvim
nvim --headless -c 'lua print("plugins:", #require("lazy").plugins(), "err:", vim.v.errmsg)' +qa
```

### Shell Scripts

```bash
bash -n nvim/install-deps.sh
```

---

## Guidelines

- Format Lua files with `stylua` (or `<leader>cf` via `conform.nvim`).
- Lazy-load Neovim plugins by event, command, filetype, or keymap unless required at startup.
- Remove unused mappings, highlight groups, and documentation references when deleting a plugin or feature.
