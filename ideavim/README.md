# IdeaVim Configuration

`.ideavimrc` for JetBrains IDEs (IntelliJ IDEA, WebStorm, PyCharm, Rider, DataGrip, GoLand, CLion, Android Studio) with keybindings aligned to the Vim and Neovim configs in this repository.

---

## Installation

```bash
ln -sf "$(pwd)/.ideavimrc" ~/.ideavimrc
# or
cp .ideavimrc ~/.ideavimrc
```

Enable the **IdeaVim** plugin in JetBrains settings, then run `:source ~/.ideavimrc` or restart the IDE.

---

## Keybindings

`<leader>` is `<Space>`. Core Vim motions (`j`, `k`, `<`, `>`, `gi`) are unchanged.

### Search & Navigation

| Shortcut               |  Mode  | Action                     | JetBrains Action ID       |
| :--------------------- | :----: | :------------------------- | :------------------------ |
| `H` / `L`              | Normal | Previous / next editor tab | `PreviousTab` / `NextTab` |
| `<C-p>` / `<leader>ff` | Normal | Find files                 | `GotoFile`                |
| `<leader>fg`           | Normal | Find in path               | `FindInPath`              |
| `<leader>fb`           | Normal | Open tabs switcher         | `Switcher`                |
| `<leader>sr`           | Normal | Replace in path            | `ReplaceInPath`           |
| `<Esc>`                | Normal | Clear search highlight     | `:nohlsearch`             |

### Splits

| Shortcut    |  Mode  | Action              | JetBrains Action ID |
| :---------- | :----: | :------------------ | :------------------ |
| `<C-w>w`    | Normal | Cycle windows       | `<C-w>w`            |
| `<C-Arrow>` | Normal | Resize active split | `ResizeToolWindow*` |

### Code Actions, Formatting & Navigation

| Shortcut     |      Mode       | Action                | JetBrains Action ID                   |
| :----------- | :-------------: | :-------------------- | :------------------------------------ |
| `<leader>ca` |     Normal      | Show intentions       | `ShowIntentionActions`                |
| `<leader>rn` |     Normal      | Rename symbol         | `RenameElement`                       |
| `<leader>cf` |     Normal      | Reformat code         | `ReformatCode`                        |
| `gcc` / `gc` | Normal / Visual | Toggle comment        | `set commentary`                      |
| `gd`         |     Normal      | Go to declaration     | `GotoDeclaration`                     |
| `gr`         |     Normal      | Find usages           | `FindUsages`                          |
| `gI`         |     Normal      | Go to implementation  | `GotoImplementation`                  |
| `K`          |     Normal      | Quick documentation   | `QuickJavaDoc`                        |
| `[d` / `]d`  |     Normal      | Previous / next error | `GotoPreviousError` / `GotoNextError` |
