# Workflow: Search & Replace

Vim alone is a competent search/replace tool — telescope makes
project-scale work pleasant. This guide collects the patterns worth
memorizing.

## Three search scopes

| Scope          | Tool                  | Trigger                              |
| -------------- | --------------------- | ------------------------------------ |
| Current buffer | Built-in `/` and `?`  | `/foo`, then `n` / `N`               |
| Current word   | Built-in `*` / `#`    | Cursor on word, `*` searches forward |
| Project        | Telescope `live_grep` | `<leader>fg`                         |
| Just TODOs     | todo-comments         | `<leader>xt` or `:TodoTelescope`     |

## Single buffer

```vim
/pattern        " forward search
?pattern        " backward search
n / N           " next / prev
*               " search word under cursor (whole word)
#               " same, backward
:noh            " clear highlight (or <Esc> in this config)
```

Substitute in current file:

```vim
:%s/old/new/g       " everywhere
:%s/old/new/gc      " confirm each
:'<,'>s/old/new/g   " inside visual selection
:5,20s/old/new/g    " lines 5-20
```

Useful flags:

- `g` — all occurrences on a line (without it, only the first)
- `c` — confirm each (`y`/`n`/`a`/`q`/`l`)
- `i` — case-insensitive (or set globally with `:set ignorecase`)
- `e` — silent on no-match (handy in `:cdo`)

## Telescope live grep

```text
<leader>fg
```

Type as you go — `ripgrep` is doing the work, so smart-case and regex
work by default.

| Picker key                  | Action                            |
| --------------------------- | --------------------------------- |
| `<C-n>` / `<C-p>`           | Next / prev                       |
| `<CR>`                      | Open in current window            |
| `<C-x>` / `<C-v>` / `<C-t>` | Open in hsplit / vsplit / tab     |
| `<C-q>`                     | Send all matches to quickfix list |
| `<C-/>`                     | Show all picker keys              |

### Filter by glob

In live grep, type your pattern, then `-- *.ts` (note the `--`) to
scope to TypeScript files only. Example:

```text
useEffect -- *.tsx
```

### Search a different directory

```vim
:Telescope live_grep search_dirs={"path/a","path/b"}
```

Easiest from a mapping if you do it often.

## Project-wide replace

The `<C-q>` → `:cdo` flow:

1. `<leader>fg` → grep `oldName`.
2. `<C-q>` → all matches drop into the quickfix list. Open it
   anytime with `:copen`.
3. Apply the substitute to every match in every file:

   ```vim
   :cdo s/oldName/newName/gc | update
   ```

   - `:cdo` iterates **entries** in quickfix.
   - `:cfdo` iterates **files** — use when the substitution should
     touch lines the grep didn't find (`:cfdo %s/old/new/g | update`).
   - `| update` saves only if the buffer changed.

4. Step through unchanged manually with `:cnext` / `:cprev`.

Tip: walk through changes in trouble for a nicer UI:

```text
<leader>fg → search
<C-q>      → into quickfix
<leader>xq → open trouble quickfix view
```

## Search for the word under cursor across the project

```vim
:Telescope grep_string
```

Bind it if you want it on a key:

```lua
map("n", "<leader>fw", "<cmd>Telescope grep_string<CR>",
    opts("Grep word under cursor"))
```

`*` searches the current buffer; `<leader>fw` searches the project.

## Useful regex patterns

Vim's substitute uses _magic_ mode by default — most metacharacters
need a `\`. The cleanest fix: prefix with `\v` (very magic).

```vim
:%s/\v(\w+)_(\w+)/\1\2/g   " snake_case → snakecase
:%s/\v\s+$//                " trim trailing whitespace
:%s/\v^\s*$\n//             " delete blank lines
:%s/\v(\d+)/[\1]/g          " wrap numbers in brackets
```

`\1`, `\2`, … reference captured groups. `&` references the entire
match.

## Find without opening the file

`<leader>fg` previews the file _under_ the picker — scroll the file
list with `<C-n>` / `<C-p>` and read the right panel. Open only when
you actually need to edit.

## Replace inside a visual selection only

```text
v                  " enter visual mode
[ select region ]
```
:                  " auto-fills :'<,'>
s/old/new/g
```

## Replace in selected files only

Send matches to quickfix from telescope, then delete the entries you
_don't_ want (open quickfix with `:copen`, then `dd` lines). Then
`:cdo s///`.

For a richer per-result toggle UI, install `nvim-pack/nvim-spectre`
(not bundled).

## TODO comments as a search surface

```text
<leader>xt    " telescope picker of every TODO/FIXME/NOTE/HACK
]t / [t       " next / prev TODO comment
```
:TodoTrouble  " all TODOs in trouble panel
:TodoTrouble keywords=TODO,FIX,FIXME
```

## Recipes

### Strip console.log from a JS project

```text
<leader>fg → console\.log
<C-q>
```
:cdo g/console\.log/d | update
```

(`:g` deletes matching lines; `:cdo` repeats per quickfix entry.)

### Rename a CSS class everywhere

```text
<leader>fg → my-old-class
<C-q>
```
:cdo s/my-old-class/my-new-class/g | update
```

LSP rename only handles symbols the language server understands — for
CSS class names, this is the workflow.

### Find every TODO I left this week

```text
:TodoTelescope
" Type the assignee or topic to filter
```
```

### Find every usage of a deprecated API and replace

```text
<leader>fg → oldApi
<C-q>
```
:cdo s/oldApi(\([^)]*\))/newApi(\1)/g | update
```

…then run tests (`<leader>tf` in each affected file or `<leader>tt`).

## When to reach for `sed`

Honestly, if it's a one-shot rename in many files and you're confident,
nothing beats:

```sh
rg -l 'oldName' | xargs sed -i 's/oldName/newName/g'
```

…but it skips git's awareness of the working tree. The `:cdo` flow
keeps everything inside nvim's undo + buffer system, which is usually
worth the extra keystroke.
