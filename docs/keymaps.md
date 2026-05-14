# Keymap Cheat Sheet

`<leader>` is `Space`. `<localleader>` is also `Space`.

Modes: **n** = normal, **i** = insert, **v** = visual, **x** = visual-block,
**t** = terminal, **s** = select.

---

## Editor basics

| Keys              | Mode | Action                                 |
| ----------------- | ---- | -------------------------------------- |
| `<Esc>`           | n    | Clear search highlight                 |
| `<leader>w`       | n    | Save file                              |
| `<leader>q`       | n    | Close window                           |
| `<leader>Q`       | n    | Quit all (force)                       |
| `j` / `k`         | n,x  | Up/down — respects wrapped lines       |
| `<C-d>` / `<C-u>` | n    | Half-page down/up, recenter            |
| `n` / `N`         | n    | Next/prev search match, recenter       |
| `<` / `>`         | v    | Indent left/right, keep selection      |
| `J` / `K`         | v    | Move highlighted lines down/up         |
| `<leader>p`       | x    | Paste without clobbering yank register |

## Windows & splits

| Keys                     | Mode | Action                            |
| ------------------------ | ---- | --------------------------------- |
| `<C-h/j/k/l>`            | n    | Move to window left/down/up/right |
| `<leader>sv`             | n    | Split vertically                  |
| `<leader>sh`             | n    | Split horizontally                |
| `<leader>se`             | n    | Equalize window sizes             |
| `<leader>sx`             | n    | Close current split               |
| `<C-Up>` / `<C-Down>`    | n    | Resize height ±2                  |
| `<C-Left>` / `<C-Right>` | n    | Resize width ±2                   |

## Buffers

| Keys         | Mode | Action                  |
| ------------ | ---- | ----------------------- |
| `<S-l>`      | n    | Next buffer             |
| `<S-h>`      | n    | Previous buffer         |
| `<leader>bd` | n    | Delete current buffer   |
| `<leader>bo` | n    | Close all other buffers |

## File explorer (neo-tree)

| Keys        | Mode | Action      |
| ----------- | ---- | ----------- |
| `<leader>e` | n    | Toggle tree |
| `<leader>o` | n    | Focus tree  |

Inside the tree: `l` open, `h` close-node, `P` preview, `Y` copy path,
`a` add, `d` delete, `r` rename, `c` copy, `m` move, `?` help.

## Telescope (fuzzy find)

| Keys         | Mode | Action            |
| ------------ | ---- | ----------------- |
| `<leader>ff` | n    | Find files in cwd |
| `<leader>fg` | n    | Live grep         |
| `<leader>fb` | n    | Open buffers      |
| `<leader>fs` | n    | Git status        |
| `<leader>fc` | n    | Git commits       |

Inside telescope: `<C-n/p>` next/prev, `<CR>` open, `<C-x>` split,
`<C-v>` vsplit, `<C-t>` tab, `<C-/>` show insert-mode keys.

## LSP (active when a server attaches)

| Keys         | Mode | Action            |
| ------------ | ---- | ----------------- |
| `gd`         | n    | Go to definition  |
| `gD`         | n    | Go to declaration |
| `gr`         | n    | References        |
| `gi`         | n    | Implementation    |
| `gt`         | n    | Type definition   |
| `K`          | n    | Hover docs        |
| `<leader>rn` | n    | Rename symbol     |
| `<leader>ca` | n,v  | Code action       |
| `<leader>cs` | n    | Signature help    |

## Diagnostics

| Keys         | Mode | Action                            |
| ------------ | ---- | --------------------------------- |
| `]d` / `[d`  | n    | Next / prev diagnostic            |
| `<leader>dl` | n    | Line diagnostic (float)           |
| `<leader>dq` | n    | Send diagnostics to location list |

## Completion (insert mode, popup visible)

| Keys                | Mode | Action                                 |
| ------------------- | ---- | -------------------------------------- |
| `<Tab>` / `<S-Tab>` | i,s  | Next / prev item, or jump snippet stop |
| `<CR>`              | i    | Confirm selected item                  |
| `<C-Space>`         | i    | Force-open completion menu             |
| `<C-b>` / `<C-f>`   | i    | Scroll docs window up / down           |
| `<C-e>`             | i    | Abort completion                       |

## AI (local Ollama)

Inline ghost-text appears automatically; the keys below interact with it.

| Keys         | Mode | Action                                   |
| ------------ | ---- | ---------------------------------------- |
| `<C-y>`      | i    | Accept ghost-text suggestion             |
| `<C-]>`      | i    | Dismiss ghost-text suggestion            |
| `<C-g>`      | i    | Request a suggestion at cursor (manual)  |
| `<leader>at` | n    | Toggle auto-suggest on/off               |
| `<leader>ag` | n,v  | `:Gen` — pick a prompt from a menu       |
| `<leader>aa` | v    | Ask a free-form question about selection |
| `<leader>ar` | v    | Review selected code                     |
| `<leader>ax` | v    | Refactor / enhance selected code         |
| `<leader>ac` | n    | Open chat                                |

## Git (gitsigns + lazygit)

| Keys         | Mode | Action                 |
| ------------ | ---- | ---------------------- |
| `<leader>gg` | n    | Open LazyGit           |
| `<leader>gG` | n    | LazyGit via toggleterm |

Gitsigns commands (no default keymap; invoke with `:Gitsigns`):
`next_hunk`, `prev_hunk`, `preview_hunk`, `stage_hunk`,
`undo_stage_hunk`, `reset_hunk`, `blame_line`, `toggle_current_line_blame`,
`diffthis`. Drop your favorites into `lua/nicola/keymaps.lua` if you use
them often.

## Tests (neotest)

| Keys         | Mode | Action                   |
| ------------ | ---- | ------------------------ |
| `<leader>tt` | n    | Run nearest test         |
| `<leader>tf` | n    | Run all tests in file    |
| `<leader>td` | n    | Debug nearest test (DAP) |
| `<leader>tl` | n    | Run last test            |
| `<leader>ts` | n    | Toggle summary panel     |
| `<leader>to` | n    | Output (floating)        |
| `<leader>tO` | n    | Output panel (split)     |
| `<leader>tx` | n    | Stop current run         |

Inside summary panel: `r` run, `d` debug, `o` output, `e` expand-all,
`m` mark, `R` run-marked, `J` next-failed, `K` prev-failed, `w` watch.

## Terminal (toggleterm)

| Keys         | Mode  | Action                    |
| ------------ | ----- | ------------------------- |
| `<C-\>`      | n,i,t | Toggle floating terminal  |
| `<leader>\h` | n     | Horizontal split terminal |
| `<leader>\v` | n     | Vertical split terminal   |
| `<leader>\f` | n     | Floating terminal         |
| `<leader>\n` | n     | Dedicated node REPL       |
| `<leader>\p` | n     | Dedicated python3 REPL    |

Inside a terminal buffer:

| Keys          | Mode | Action                     |
| ------------- | ---- | -------------------------- |
| `<Esc>`       | t    | Leave terminal-insert mode |
| `<C-h/j/k/l>` | t    | Move to adjacent window    |

## Harpoon (pinned files)

| Keys                     | Mode | Action                           |
| ------------------------ | ---- | -------------------------------- |
| `<leader>ha`             | n    | Add current file to harpoon list |
| `<leader>hh`             | n    | Open quick-menu                  |
| `<leader>1`..`<leader>4` | n    | Jump to harpoon slot 1-4         |

## Trouble (diagnostic panels)

| Keys         | Mode | Action                       |
| ------------ | ---- | ---------------------------- |
| `<leader>xx` | n    | Workspace diagnostics        |
| `<leader>xX` | n    | Current-buffer diagnostics   |
| `<leader>xs` | n    | Symbols (right panel)        |
| `<leader>xl` | n    | LSP references (right panel) |
| `<leader>xq` | n    | Quickfix list                |
| `<leader>xt` | n    | TODO comments (telescope)    |

Inside trouble: `<CR>` jump, `q` close, `r` refresh, `o` open + close,
`<Tab>` fold, `?` help.

## Comments

| Keys         | Mode | Action                             |
| ------------ | ---- | ---------------------------------- |
| `gcc`        | n    | Toggle current line                |
| `gc{motion}` | n    | Toggle motion (`gcap` = paragraph) |
| `gc`         | v    | Toggle selection                   |
| `gbc`        | n    | Block-comment line                 |

## Surround

`{motion}` is any vim motion (`iw` word, `is` sentence, `ap` paragraph, …).
`{char}` is any of `"`, `'`, `` ` ``, `(`, `[`, `{`, `<`, `t` (tag), or any
single char.

| Keys               | Mode | Action                    |
| ------------------ | ---- | ------------------------- |
| `ys{motion}{char}` | n    | Surround motion with char |
| `yss{char}`        | n    | Surround entire line      |
| `ds{char}`         | n    | Delete surrounding char   |
| `cs{old}{new}`     | n    | Change surrounding pair   |
| `S{char}`          | v    | Surround selection        |

Example: `ysiw"` = wrap word in quotes; `cs"'` = change "..." to '...';
`ds(` = delete surrounding parens.

## TODO comments

| Keys         | Mode | Action                   |
| ------------ | ---- | ------------------------ |
| `]t` / `[t`  | n    | Next / prev TODO comment |
| `<leader>xt` | n    | TODOs in telescope       |

`:TodoTrouble` opens them in trouble; `:TodoQuickFix` in quickfix.

## Treesitter incremental selection

| Keys        | Mode | Action                                   |
| ----------- | ---- | ---------------------------------------- |
| `<C-space>` | n    | Start / expand selection to next TS node |
| `<BS>`      | x    | Shrink selection one node                |

## Bufferline

Bufferline only renders the tabs — actual switching uses `<S-l>` /
`<S-h>` (see Buffers section). Click a tab with `<LeftMouse>` to jump.

---

## Defaults worth remembering (built-in vim/nvim)

These aren't from this config but you'll use them constantly:

| Keys                          | Action                                           |
| ----------------------------- | ------------------------------------------------ |
| `:%s/foo/bar/g`               | Project-file find/replace                        |
| `gd` (overridden → LSP) / `*` | Search word under cursor                         |
| `ciw` / `ci"` / `ci(`         | Change inner word / quotes / parens              |
| `daw` / `dap`                 | Delete a word / paragraph                        |
| `>ap` / `<ap`                 | Indent / dedent paragraph                        |
| `<C-o>` / `<C-i>`             | Jumplist back / forward                          |
| `g;` / `g,`                   | Change list back / forward                       |
| `''`                          | Jump to last cursor position                     |
| `mA` then `'A`                | Set/jump file-global mark `A`                    |
| `q{a-z}`                      | Record macro; `@{a-z}` to replay; `@@` to repeat |
| `:e <path>` / `:e .`          | Edit file / open netrw at cwd                    |
| `:bd` / `:bd!`                | Delete buffer (force)                            |
| `gv`                          | Reselect last visual selection                   |
| `.`                           | Repeat last change                               |

---

## Customizing

All keymaps are in **one file**: `lua/nicola/keymaps.lua`. Plugin-local
ones live in the plugin's own file under `lua/nicola/plugins/`. Search
for a key with:

```vim
:verbose map <leader>ff
```

to see who set it.
