# Workflow: Writing Code

The everyday loop: open file, edit, save, repeat. This doc covers the
moving parts you'll touch every minute.

## The "core loop"

1. Open a file (`<leader>ff` to fuzzy-find, `<leader>e` to browse).
2. LSP attaches on first read of a known filetype. Confirm with
   `:LspInfo` if in doubt.
3. Start typing. After ~1 char the cmp popup appears with LSP /
   snippet / buffer / path suggestions.
4. **In parallel**, llm.nvim drops a dim ghost-text suggestion at the
   cursor when you pause for ~250 ms.
5. Save with `<leader>w` or `:w`. conform.nvim formats the file.

That's it. Everything else is a refinement of one of those steps.

## Completion (nvim-cmp)

When the popup is open:

| Key                 | Action                             |
| ------------------- | ---------------------------------- |
| `<Tab>` / `<S-Tab>` | Next / prev item                   |
| `<CR>`              | Accept selected item               |
| `<C-Space>`         | Force-open menu (e.g. after a `.`) |
| `<C-b>` / `<C-f>`   | Scroll the docs side-panel         |
| `<C-e>`             | Dismiss menu                       |

Source priorities (highest first):

1. LSP — semantic completions from the language server
2. LuaSnip — registered snippets
3. Path — paths when you type `./...` / `~/...`
4. Buffer — words from open buffers (≥ 3 chars)

The little tag on the right of each item (`[LSP]`, `[Snip]`, `[Buf]`,
`[Path]`) tells you the source.

## LSP navigation

Once a server attaches, these keymaps are buffer-local:

| Key          | Action                                                        |
| ------------ | ------------------------------------------------------------- |
| `gd`         | Go to definition                                              |
| `gD`         | Go to declaration                                             |
| `gr`         | References (uses telescope picker)                            |
| `gi`         | Implementation                                                |
| `gt`         | Type definition                                               |
| `K`          | Hover docs (press `K` again to enter the float; `q` to close) |
| `<leader>cs` | Signature help (parameter hints)                              |

Jump back with `<C-o>`, forward with `<C-i>`. These are the vim
_jumplist_, not LSP — they work for any motion.

## Rename & code actions

| Key          | Action                                                  |
| ------------ | ------------------------------------------------------- |
| `<leader>rn` | Rename symbol under cursor (project-wide via LSP)       |
| `<leader>ca` | Code action menu (auto-imports, quick fixes, refactors) |

The rename prompt and code-action picker are routed through
**dressing.nvim**, so they show up as a centered, telescope-styled UI.

## Diagnostics

LSP shoves diagnostics into the gutter and as virtual text. To
navigate them:

| Key          | Action                                    |
| ------------ | ----------------------------------------- |
| `]d` / `[d`  | Next / prev                               |
| `<leader>dl` | Float for the current line (full message) |
| `<leader>dq` | Send all to the location list (`:lopen`)  |
| `<leader>xX` | Buffer diagnostics in trouble panel       |
| `<leader>xx` | Workspace diagnostics in trouble panel    |

## Snippets

The `friendly-snippets` collection covers most ecosystems. Type a
trigger (e.g. `func` in Go, `cl` in JS for `console.log`), and either:

- Select it from the cmp popup with `<CR>`, or
- Type the full trigger then `<Tab>` to expand inline.

Once expanded, `<Tab>` jumps to the next placeholder, `<S-Tab>` to the
previous. To see the snippets for the current filetype:

```vim
:lua print(vim.inspect(vim.tbl_keys(require('luasnip').get_snippets(vim.bo.filetype))))
```

To add your own, drop a JSON / Lua snippet file under
`~/.local/share/nvim/lazy/friendly-snippets/snippets/<lang>/` — or
better, make a sibling collection and `require("luasnip.loaders.from_vscode").load({ paths = "..." })`.

## Formatting

| Trigger         | Result                          |
| --------------- | ------------------------------- |
| `:w`            | Format on save via conform.nvim |
| `<leader>f` (n) | Format entire buffer now        |
| `<leader>f` (v) | Format selected range           |

Per-filetype formatters live in `lua/nicola/plugins/formatter.lua`.
Add a new one:

```lua
formatters_by_ft = {
    ...
    go = { "gofumpt", "goimports" },
}
```

…then `:MasonInstall gofumpt goimports` (or add to mason-tool-installer).

When **no external formatter** is registered for the filetype, conform
falls back to `vim.lsp.buf.format()` (because `lsp_fallback = true`).

## Auto-pairs & auto-tags

- `nvim-autopairs` closes `()`, `[]`, `{}`, quotes, backticks.
- `nvim-ts-autotag` (treesitter) auto-closes and auto-renames HTML / JSX
  tags. Change `<div>foo</div>` to `<section>foo</section>` by editing
  the open tag — the close tag follows.

## Comments

| Key          | Action                            |
| ------------ | --------------------------------- |
| `gcc`        | Toggle current line               |
| `gc{motion}` | e.g. `gcap` = comment a paragraph |
| `gc` (v)     | Toggle selection                  |
| `gbc`        | Block-style comment               |

JSX, Vue, Astro, etc. use `nvim-ts-context-commentstring` so you get
`{/* ... */}` inside JSX and `// ...` outside — automatically.

## Surround

Manipulate the pair around a target:

| Key           | Action                          |
| ------------- | ------------------------------- |
| `ysiw"`       | Wrap word in `"..."`            |
| `ysip{`       | Wrap paragraph in `{ ... }`     |
| `cs"'`        | Change `"..."` → `'...'`        |
| `ds(`         | Delete surrounding parens       |
| `Sb` (visual) | Surround selection with `(...)` |

## Treesitter incremental selection

Useful when you need to grow a selection by syntax node, not by line:

| Key             | Action                                  |
| --------------- | --------------------------------------- |
| `<C-space>`     | Start / grow selection to next AST node |
| `<BS>` (visual) | Shrink one node                         |

Great for "select this whole function then comment it out" with one
chord.

## A typical edit session

```text
<leader>ff  →  pick file
gd          →  jump to a callee
K           →  hover docs
<leader>ca  →  auto-import its dep
<leader>rn  →  rename a variable
gcc         →  comment a debug line
<leader>w   →  save (auto-format)
[d          →  jump to the next diagnostic
<leader>ca  →  apply quick-fix
<leader>w
```
