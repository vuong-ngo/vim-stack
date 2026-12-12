# Contributing to Vim Stack

Thank you for contributing to **Vim Stack**. This repository maintains synchronized configurations across **Minimal Vim** (`vim/`), **Neovim** (`nvim/`), and **JetBrains IdeaVim** (`ideavim/`) so keybindings, UI conventions, and Tmux navigation stay consistent across environments.

<p align="center">
  <img src="assets/architecture.svg" alt="Vim Stack Architecture" width="820" style="max-width: 100%; border-radius: 8px;" />
</p>

---

## Keymap & Behavior Sync Contract

> [!IMPORTANT]
> When adding, changing, or removing a shared keybinding or behavior, update the equivalent configuration in all applicable editors and keep every README table in sync.

- **Shared bindings:** Keep `<Space>` as `<leader>`, preserve vanilla Vim motions (`j`, `k`, `s`, `S`, `f`, `t`, `gi`), and keep synchronized triggers aligned (`H`/`L`, `<leader>1..9`, `<C-w>h/j/k/l`, `:Lex` / `<leader>e`, `gcc`/`gc`, `<leader>cf`, `<leader>ff`/`<C-p>`, `<leader>fg`, `<leader>sr`).
- **UI parity:** Keep Vim and Neovim aligned on 100% transparent Catppuccin Mocha styling (`bg=NONE`), underlined active buffer tabs, `o` as the unsaved/modified marker (nothing shown when saved), and mode shown in the statusline (`noshowmode` / `showmode = false`).
- **Documentation to update on changes:**
  1. [README.md](README.md)
  2. [vim/README.md](vim/README.md)
  3. [nvim/README.md](nvim/README.md)
  4. [ideavim/README.md](ideavim/README.md)

---

## Repository Architecture

### Minimal Vim (`vim/`)
Self-contained, zero-plugin configuration for SSH sessions, containers, and minimal Linux environments:
- **[vim/.vimrc](vim/.vimrc)**: Pure Vimscript only — no plugin manager or third-party packages. Includes native Catppuccin Mocha highlights, transparent tabline/statusline, `<C-w>h/j/k/l` Tmux bridge, `<leader>1..9` buffer jumps, Netrw `:Lex` defaults, `rg` `:grep`, and `ToggleCommentNative()` (`gcc`/`gc`).

### Neovim (`nvim/`)
Modular setup built directly on **`lazy.nvim`** (no LazyVim distribution overhead):
- **[nvim/init.lua](nvim/init.lua)**: Entry point loading `options`, `lazy`, `autocmds`, `keymaps`, `tmux`, and `tabline`.
- **[nvim/install-deps.sh](nvim/install-deps.sh)**: Idempotent OS runtime dependency installer (`neovim`, `git`, `ripgrep`, `fd`, `curl`, `unzip`, `tree-sitter-cli`, clipboard tool).
- **[nvim/lua/config/](nvim/lua/config/)**:
  - `lazy.lua`: `lazy.nvim` bootstrap (`defaults.lazy = true`, unused built-in plugins disabled).
  - `options.lua`: Core editor options, diagnostics config, `laststatus = 3`, `showmode = false`.
  - `keymaps.lua`: Leader groups, `:Lexplore`/`:Lex`/`:Explore` + `<leader>e`, `:Bd`/`:Bdo`, pickers, Zen mode, Scratch buffer, toggles.
  - `autocmds.lua`: Yank highlight, safe `checktime` reload, cursor restore, auto-mkdir, split resize, `q`/`<Esc>` close helpers.
  - `tmux.lua`: Zero-plugin `<C-w>h/j/k/l` Neovim-Tmux navigation, `<C-Arrow>` split resize, and `<leader>t*` Tmux runner pane commands.
  - `tabline.lua`: Zero-plugin transparent native buffer tabline with `<leader>1..9` jump and mouse click handlers.
- **[nvim/lua/plugins/](nvim/lua/plugins/)**: Four domain modules — keep plugins lazy-loaded and avoid duplicates (`ui.lua`, `editor.lua`, `coding.lua`, `lsp.lua`).

### JetBrains IdeaVim (`ideavim/`)
- **[ideavim/.ideavimrc](ideavim/.ideavimrc)**: Synchronized bindings for IntelliJ IDEA, Rider, DataGrip, PyCharm, WebStorm, and CLion.

---

## Testing Changes

### Vim
```bash
vim -Nu vim/.vimrc
```
Verify startup has zero errors, `noswapfile` and `noshowmode` are active, `BufferTabLine()` renders cleanly, and `gcc`/`gc` skips blank lines.

### Neovim
```bash
cp -r nvim ~/.config/nvim
nvim --headless -c 'lua print("plugins:", #require("lazy").plugins())' +qa
```
Then open `nvim` interactively to verify `:Lazy`, `:checkhealth`, `<leader>e` / `:Lex`, `<C-w>h/j/k/l` inside Tmux, and transparent highlights.

### Shell Scripts
```bash
bash -n nvim/install-deps.sh
```

---

## Code Quality Standards

- **Formatting:** Format Lua files with `stylua` (or `<leader>cf` via `conform.nvim`; Format-on-Save is off by default and toggleable with `<leader>uf`).
- **Keep startup lean:** Lazy-load new Neovim plugins by event, command, filetype, or keymap; avoid adding redundant plugins when `snacks.nvim` or native Neovim 0.11+ APIs already provide the feature.
- **No dead code or stale docs:** Remove unused mappings, variables, and outdated documentation references in the same commit.
