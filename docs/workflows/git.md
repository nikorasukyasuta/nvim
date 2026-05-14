# Workflow: Git

Two complementary tools:

| Tool              | Best for                                                                                             |
| ----------------- | ---------------------------------------------------------------------------------------------------- |
| **gitsigns.nvim** | Per-line decisions while editing — preview / stage / reset a single hunk without leaving the buffer. |
| **lazygit**       | Anything multi-file: staging, committing, branching, conflict resolution, history, push/pull.        |

Pick the smallest one that does the job.

## At a glance

| Key          | Action                                       |
| ------------ | -------------------------------------------- |
| `<leader>gg` | Open lazygit (full-screen)                   |
| `<leader>gG` | Open lazygit inside a toggleterm float       |
| `<leader>fs` | Telescope: git status (changed files picker) |
| `<leader>fc` | Telescope: git commits with diff preview     |

## Gitsigns (in-buffer)

The gutter signs show change kind:

| Sign | Meaning                        |
| ---- | ------------------------------ |
| `│`  | Added / changed line           |
| `_`  | Deleted (above)                |
| `‾`  | Top-of-file delete             |
| `~`  | Changed + deleted on same line |
| `┆`  | Untracked file                 |

Gitsigns commands (no default keymaps in this config — add the ones
you use to `keymaps.lua`):

| Command                               | Action                                  |
| ------------------------------------- | --------------------------------------- |
| `:Gitsigns next_hunk` / `prev_hunk`   | Walk hunks                              |
| `:Gitsigns preview_hunk`              | Float showing the diff for current hunk |
| `:Gitsigns stage_hunk`                | Stage just this hunk                    |
| `:Gitsigns undo_stage_hunk`           | Undo last stage                         |
| `:Gitsigns reset_hunk`                | Discard hunk                            |
| `:Gitsigns blame_line`                | Float: who last touched this line       |
| `:Gitsigns toggle_current_line_blame` | Inline blame at eol                     |
| `:Gitsigns diffthis`                  | Diff buffer vs HEAD in a split          |

### Suggested keymaps to add

Drop these into `lua/nicola/keymaps.lua` if you use them often:

```lua
local gs = function(action) return function() require("gitsigns")[action]() end end
map("n", "]h", gs("next_hunk"),   opts("Next git hunk"))
map("n", "[h", gs("prev_hunk"),   opts("Prev git hunk"))
map("n", "<leader>gp", gs("preview_hunk"), opts("Preview hunk"))
map("n", "<leader>gs", gs("stage_hunk"),   opts("Stage hunk"))
map("n", "<leader>gr", gs("reset_hunk"),   opts("Reset hunk"))
map("n", "<leader>gb", gs("blame_line"),   opts("Blame line"))
map("n", "<leader>gd", gs("diffthis"),     opts("Diff vs HEAD"))
```

## LazyGit (multi-file)

`<leader>gg` opens the full TUI. The basics:

| Key (inside lazygit) | Action                                                     |
| -------------------- | ---------------------------------------------------------- |
| `<Tab>`              | Cycle panels (status / files / branches / commits / stash) |
| `<Space>`            | Stage / unstage file or hunk                               |
| `a`                  | Stage / unstage everything                                 |
| `c`                  | Commit (opens editor)                                      |
| `C`                  | Commit with verbose / amend menu                           |
| `P`                  | Push                                                       |
| `p`                  | Pull                                                       |
| `f`                  | Fetch                                                      |
| `s`                  | Stash                                                      |
| `b`                  | Open branches panel                                        |
| `?`                  | Help                                                       |
| `q`                  | Quit                                                       |

Lazygit's own keys mirror lazygit's docs — this config doesn't override
them.

### Tip: configure delta

Add `~/.config/lazygit/config.yml`:

```yaml
git:
  paging:
    colorArg: always
    pager: delta --dark --paging=never
```

…and install `delta` (`pacman -S git-delta` / `brew install git-delta`).
Diffs become readable.

## Workflows

### "I want to stage just part of this file"

In the buffer:

```vim
:Gitsigns next_hunk    " walk to the change you want
:Gitsigns preview_hunk " confirm
:Gitsigns stage_hunk
```

Or open lazygit (`<leader>gg`) → press `<Enter>` on the file → press
`<Space>` on the lines you want.

### "Resolve a merge conflict"

The conflict markers (`<<<<<<<`, `=======`, `>>>>>>>`) are
syntax-highlighted by treesitter. Useful motions:

```vim
/<<<<<<<       " jump to next conflict
dd...          " delete the side you don't want, plus the markers
```

For richer 3-way merging, `diffview.nvim` is the natural addition
(`:DiffviewOpen` once installed).

### "Find when a line changed"

`<leader>fc` (telescope git commits) with the cursor on the file —
narrow with the line number or function name. Hit `<CR>` to check out
the commit, `<C-d>` to diff against current.

Or use lazygit's "log" pane on the file (press `<Enter>` on a file in
the status panel, then `<C-l>`).

### "Quick fix in a different branch then come back"

```text
<leader>gg        " lazygit
b                 " branches
[ select branch ] <Space>   " switch
[ make fix, save ]
<leader>gg → c    " commit
P                 " push
b → [ original branch ] <Space>
```

## Inside a fugitive-less world

This config does **not** ship `vim-fugitive`. If you miss `:Git` and
`:Gstatus`, you have two paths:

1. Add `tpope/vim-fugitive` as a new file under `lua/nicola/plugins/`.
2. Get used to lazygit + gitsigns — they cover 95% of fugitive's value
   with less Vim-script lore.

## Diff a single file vs HEAD

```text
:Gitsigns diffthis
```

Closes with `:q`. For multi-file diffs add `diffview.nvim`.
