# Workflow: Refactoring

Ordered from "surgical" to "broad". Pick the smallest tool that does
the job.

## 1. Single-symbol rename (LSP)

| Key          | Action                                        |
| ------------ | --------------------------------------------- |
| `<leader>rn` | Rename symbol under cursor across the project |

The LSP renames every reference in the workspace — not just open
buffers. Use it for:

- Variables, functions, types, classes
- TypeScript / Python / Go / Lua / Rust — works anywhere the language
  server supports `textDocument/rename`.

When it won't work:

- The symbol is a JSON key, markdown link, or anything not understood
  by the LSP. Use grep + `:cdo s///` (see § 5).
- The server lacks rename support. `:LspInfo` shows capabilities.

## 2. Code action (LSP)

| Key          | Action                   |
| ------------ | ------------------------ |
| `<leader>ca` | Code action menu (n / v) |

Code actions are LSP-supplied refactors and fixes:

- "Add missing import"
- "Extract function" / "Extract variable" (depending on server)
- "Convert to arrow function" / "Convert to async"
- "Quick fix this diagnostic" (sometimes the fastest way to silence a
  warning correctly)

In visual mode, the actions menu narrows to range-scoped refactors
(extract, inline, …) when the server supports them.

## 3. Surround / unsurround

`nvim-surround` covers the "change/add/remove brackets, quotes, tags"
case:

| Sequence          | Effect                                             |
| ----------------- | -------------------------------------------------- |
| `ysiw"`           | Wrap word: `foo` → `"foo"`                         |
| `ysip{`           | Wrap paragraph in `{ }`                            |
| `cs"'`            | Change `"foo"` → `'foo'`                           |
| `cst<div>`        | Change tag (`<span>foo</span>` → `<div>foo</div>`) |
| `ds(`             | Delete surrounding parens                          |
| `S<tag>` (visual) | Surround selection with HTML tag                   |

JSX / HTML aware via treesitter — `cst` understands tag elements, not
just `<` and `>`.

## 4. Comment / uncomment

| Key          | Action                            |
| ------------ | --------------------------------- |
| `gcc`        | Toggle current line               |
| `gc{motion}` | Toggle range (`gcap` = paragraph) |
| `gc` (v)     | Toggle selection                  |
| `gbc`        | Block-comment line                |

Filetype-aware: JSX flips between `// ...` outside tags and
`{/* ... */}` inside, thanks to `nvim-ts-context-commentstring`.

## 5. Project-wide find & replace (no plugin)

This is the bread-and-butter "I renamed a constant in 30 files"
workflow. No extra plugin needed:

### Path A — `:%s` in one file

```vim
:%s/oldName/newName/gc
```

`c` = confirm each replacement.

### Path B — telescope + quickfix + `:cdo`

For project-wide:

1. `<leader>fg` → live grep `oldName`.
2. `<C-q>` → send all matches to the **quickfix list**.

3. ```vim
   :cdo s/oldName/newName/gc | update
   ```

   - `:cdo` runs the command for every entry in quickfix.
   - `s///` is the substitute (use `s/.../.../gc` to confirm each).
   - `| update` writes the buffer if it changed.

4. (Optional) `:cnext` / `:cprev` to walk results manually.

This is faster than any plugin once you've done it a few times.

### Path C — install nvim-spectre

For a _visual_ replace UI (preview before applying, regex / glob
support, per-result toggle), add `nvim-pack/nvim-spectre`. It's not in
this config — see [plugins.md → not installed](../plugins.md) for the
exact snippet.

## 6. Refactor with AI

When you don't know the exact transformation, describe it:

1. Visually select the code (`vap` for paragraph, `vif` for inside a
   function with treesitter).
2. `<leader>ax` → "Refactor / Enhance" replaces the selection with an
   AI-rewritten version.
3. Or `<leader>ag` → choose a custom prompt like `Fix_Bug`.

Tips:

- For "rewrite to use modern X", select narrowly. The smaller the
  selection, the more focused the model.
- The result is `replace = true` for `Enhance_Code` / `Fix_Bug` —
  it overwrites the selection. Have `u` (undo) ready.
- Always re-run formatter / tests after an AI refactor.

## 7. Move code (no plugin)

Vim's built-ins handle most "move this block somewhere else":

| Sequence                 | Effect                                         |
| ------------------------ | ---------------------------------------------- |
| `dap` then `p` elsewhere | Cut paragraph, paste                           |
| `:m +5`                  | Move current line down 5                       |
| `:5,10m 30`              | Move lines 5-10 to after line 30               |
| `>ap` / `<ap`            | Indent / dedent paragraph                      |
| In visual: `J` / `K`     | Move highlighted lines up / down (this config) |

## 8. Treesitter-scoped operations

Selecting a _function_ / _block_ / _parameter_ exactly is what
treesitter incremental selection is for:

```text
<C-space>         " start at smallest node
<C-space><C-space> " grow until the function is selected
```
gc                 " comment it
" or
<leader>ax         " AI-refactor it
" or
ys`{`              " wrap it in braces
```

If you want named text objects like `iaf` ("inside a function"),
add `nvim-treesitter/nvim-treesitter-textobjects` — not in this
config by default but a small win.

## Refactor checklist

After any non-trivial refactor:

1. `<leader>w` — save (triggers formatter)
2. `<leader>xX` — buffer diagnostics, fix anything LSP complains about
3. `<leader>tf` — run tests in the file
4. `<leader>gd` (with the gitsigns keymap installed) — eyeball the
   diff vs HEAD one more time
5. `<leader>gg` — stage and commit via lazygit
