# Workflow: Navigation

How to move fast through a codebase, a session, and a single file.

## Three scales of "move"

| Scale              | Tool                         | When                                                |
| ------------------ | ---------------------------- | --------------------------------------------------- |
| Across the project | **Telescope**                | "I know roughly what I want, fuzzy-match me to it." |
| Across active work | **Harpoon**                  | "I'm cycling between 3-4 files all day."            |
| Within a file      | **vim motions + treesitter** | The smallest unit. Don't reach for a plugin here.   |

There's also **neo-tree** for browsing visually, and the **buffer
list** for everything you've opened.

## Telescope — fuzzy find anything

| Key          | What it finds                             |
| ------------ | ----------------------------------------- |
| `<leader>ff` | Files (`git ls-files` + untracked)        |
| `<leader>fg` | Live grep across the project (needs `rg`) |
| `<leader>fb` | Open buffers                              |
| `<leader>fs` | Git status (changed files)                |
| `<leader>fc` | Git commits — preview diffs, check out    |

Inside a picker:

| Key               | Action                                     |
| ----------------- | ------------------------------------------ |
| `<C-n>` / `<C-p>` | Next / prev                                |
| `<CR>`            | Open in current window                     |
| `<C-x>`           | Open in horizontal split                   |
| `<C-v>`           | Open in vertical split                     |
| `<C-t>`           | Open in new tab                            |
| `<C-q>`           | Send all results to quickfix               |
| `<C-/>`           | Show all picker keymaps                    |
| `<Esc>`           | Close picker (also `<C-c>` in insert mode) |

Live grep tips:

- Add `--` then a glob to scope: `MyClass -- *.ts`
- Wrap a phrase in quotes for literal match.
- Use `<C-q>` to dump matches into quickfix, then iterate with `:cn` /
  `:cp` and bulk-replace with `:cdo s/foo/bar/gc | update`.

## Harpoon — pinned files

For the 3-4 files you keep switching between right now.

| Key              | Action                                  |
| ---------------- | --------------------------------------- |
| `<leader>ha`     | Add current file to the harpoon list    |
| `<leader>hh`     | Open quick-menu (edit, reorder, delete) |
| `<leader>1`..`4` | Jump to slot 1-4 directly               |

In the quick-menu you can edit the list like any buffer (lines are
paths) — save with `:w` to persist.

Mental model: telescope is search, harpoon is _bookmarks for now_.

## Neo-tree — visual browser

| Key         | Action              |
| ----------- | ------------------- |
| `<leader>e` | Toggle              |
| `<leader>o` | Focus existing tree |

Inside the tree (selected keys):

| Key          | Action                            |
| ------------ | --------------------------------- |
| `l` / `<CR>` | Open file / expand dir            |
| `h`          | Close node                        |
| `P`          | Preview in floating window        |
| `a`          | Add file (end with `/` for a dir) |
| `d`          | Delete                            |
| `r`          | Rename                            |
| `c`          | Copy                              |
| `m`          | Move                              |
| `H`          | Toggle hidden files               |
| `R`          | Refresh                           |
| `?`          | Show all keys                     |

Filtered by default: `.git`, gitignored files, `.DS_Store`. Toggle
gitignored with `H`. Tweak in `lua/nicola/plugins/neotree.lua`.

## Buffers

A buffer is "a file you've opened". Switching is free — vim keeps them
in memory.

| Key               | Action                          |
| ----------------- | ------------------------------- |
| `<S-l>` / `<S-h>` | Next / prev buffer              |
| `<leader>fb`      | Telescope picker of all buffers |
| `<leader>bd`      | Delete current buffer           |
| `<leader>bo`      | Delete all _other_ buffers      |

The bufferline at the top shows them. Click a tab with `<LeftMouse>`
to jump.

## Within a file — vim motions

Don't underestimate the built-ins:

| Key                | Action                                          |
| ------------------ | ----------------------------------------------- |
| `w` / `b` / `e`    | Word forward / back / to end                    |
| `0` / `^` / `$`    | Line start / first non-blank / end              |
| `gg` / `G` / `42G` | Top / bottom / line 42                          |
| `H` / `M` / `L`    | Top / middle / bottom of screen                 |
| `f{c}` / `F{c}`    | Jump to next/prev `c` on the line               |
| `t{c}` / `T{c}`    | Jump _before_ next/prev `c` (good with `d`/`c`) |
| `*` / `#`          | Search word under cursor forward / back         |
| `%`                | Matching bracket / pair                         |
| `{` / `}`          | Prev / next paragraph                           |
| `<C-o>` / `<C-i>`  | Jumplist back / forward                         |
| `g;` / `g,`        | Change list back / forward                      |
| `''`               | Last cursor position                            |
| `gv`               | Reselect last visual selection                  |
| `.`                | Repeat last edit                                |

### Treesitter incremental selection

Better than v-then-motion when selecting by syntax:

| Key             | Action                            |
| --------------- | --------------------------------- |
| `<C-space>`     | Start / grow to the next AST node |
| `<BS>` (visual) | Shrink one node                   |

Example: from inside a function body, two `<C-space>`s often select
"the whole function".

## Marks

Marks are file-or-global bookmarks set with `m{letter}` and jumped to
with `'{letter}` (line) or `` `{letter} `` (exact position).

| Mark        | Scope                          |
| ----------- | ------------------------------ |
| `ma` … `mz` | File-local                     |
| `mA` … `mZ` | Global (any file, any session) |

Use globals for "anchor files I want to come back to from anywhere";
use harpoon when you need a list, not single anchors.

## Project / session

This config doesn't ship a session manager — by design, harpoon +
telescope cover most "where was I?" cases. If you want a true session
manager (restore window layout, cursor positions, jumplist), add
`folke/persistence.nvim`.

## Quickfix & location list

- **Quickfix** (`:copen`) — project-wide. LSP references and telescope
  `<C-q>` push results here. Iterate with `:cn` / `:cp`.
- **Location list** (`:lopen`) — window-local. `<leader>dq` puts
  diagnostics here.
- Trouble (`<leader>xq`, `<leader>xl`) gives both a prettier UI.

## A typical "find and edit" session

```text
<leader>fg → "TODO"          → all TODOs in project
<C-q>                         → into quickfix
:cdo s/TODO/DONE/gc | update  → walk them, replace, save each
<leader>ha                    → pin a file mid-task
[ work happens ]
<leader>1                     → jump back to pinned file
<C-o> <C-o>                   → step back through jumps
```
