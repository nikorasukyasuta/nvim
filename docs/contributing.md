# Contributing — Conventions for Adding Plugins

This config is mostly future-you's responsibility. The rules below
exist so the next plugin you drop in still loads fast, doesn't fight
existing plugins, and is easy to find six months from now.

## The cardinal rules

1. **One plugin per file** under `lua/nicola/plugins/`. The filename
   is the plugin's short name (`comment.lua`, not `numToStr.lua`).
2. **Lazy-load by default.** If a plugin doesn't need to be active
   at startup, give it a trigger (`event`, `cmd`, `keys`, `ft`).
3. **Keep keymaps in one place.** Global keymaps go in
   `lua/nicola/keymaps.lua`. Plugin-local keymaps that need access
   to the plugin's Lua module live in the plugin's own file.
4. **Don't double-bind.** Before adding a new keymap, grep for the
   `<lhs>` in `lua/nicola/`. Resolve collisions before merging.
5. **Document non-obvious choices** at the top of the plugin file
   with a 1-3 line comment explaining _why_, not what.
6. **No silent failures.** If a plugin requires external state
   (Ollama, lazygit, …), say so in the file's header comment and in
   [setup.md](setup.md).

## File template

Use this scaffold for every new plugin. Copy/paste, then prune.

```lua
-- <plugin name>: <one-line description of what it does>.
-- <why we want it / non-obvious notes>. Keymaps in
-- lua/nicola/keymaps.lua under the <leader>X group (if applicable).

return {
    "<github-owner>/<repo>",
    -- Pick ONE of: event / cmd / keys / ft. If none fits, omit
    -- (loads eagerly — only do this for colorschemes and rare
    -- plugins that need to hook startup).
    event = "VeryLazy",
    -- cmd = { "MyCmd" },
    -- keys = { { "<leader>x", desc = "..." } },
    -- ft = { "go", "rust" },

    dependencies = {
        -- Only list plugins this one truly needs. Don't list
        -- plenary unless the plugin says so in its README.
    },

    -- Prefer opts = {} for tables that get passed to setup().
    -- Use config = function() ... end only when you need to do
    -- something setup() can't (extra setup calls, autocmds,
    -- keymaps that need require()d module values).
    opts = {
        -- ...
    },

    -- If your plugin needs keymaps that require()d its module:
    -- config = function(_, opts)
    --     require("the-plugin").setup(opts)
    --     vim.keymap.set("n", "<leader>x", function()
    --         require("the-plugin").do_thing()
    --     end, { desc = "..." })
    -- end,
}
```

## Lazy-load trigger cheat-sheet

| Trigger                                  | Use when                                                      | Example                                   |
| ---------------------------------------- | ------------------------------------------------------------- | ----------------------------------------- |
| `event = "VeryLazy"`                     | UI / supporting plugins not needed at startup.                | which-key, dressing, bufferline, surround |
| `event = { "BufReadPre", "BufNewFile" }` | Loads when _any_ file opens; e.g. LSP, treesitter, formatter. | lspconfig, conform, treesitter            |
| `event = "InsertEnter"`                  | Needed only when typing.                                      | nvim-cmp, autopairs                       |
| `cmd = { "MyCmd" }`                      | A plugin you invoke explicitly.                               | lazygit, neotest, toggleterm              |
| `keys = { "<leader>x" }`                 | Triggered only by a keypress.                                 | trouble, harpoon                          |
| `ft = { "go" }`                          | Filetype-specific tools.                                      | language extensions                       |
| `lazy = false, priority = 1000`          | Colorschemes only.                                            | kanagawa                                  |

If you don't pick a trigger, lazy.nvim loads the plugin eagerly,
which adds to startup time. Always pick the strictest trigger that
still works.

## Keymap conventions

### Where keys live

- **Global keymaps** → `lua/nicola/keymaps.lua`.
- **Plugin-local keymaps that need `require("plugin")`** → inside the
  plugin's `config = function()`.
- **`keys = {...}` in the lazy spec** → lazy-load trigger only;
  prefer the two above for the actual binding so they're discoverable
  from one file.

### Namespace

`<leader>` prefixes are grouped (see [overview.md → keymap namespaces](overview.md#keymap-namespaces)):

| Prefix      | Owner                                  |
| ----------- | -------------------------------------- |
| `<leader>a` | AI                                     |
| `<leader>b` | Buffers                                |
| `<leader>c` | Code (LSP code action, signature help) |
| `<leader>d` | Diagnostics                            |
| `<leader>f` | Find (telescope) / Format              |
| `<leader>g` | Git                                    |
| `<leader>h` | Harpoon                                |
| `<leader>r` | Rename                                 |
| `<leader>s` | Splits                                 |
| `<leader>t` | Tests                                  |
| `<leader>\` | Terminals                              |
| `<leader>x` | Trouble                                |

**Adding a new namespace?** Pick a letter not in the table, then add
it to:

1. `lua/nicola/plugins/which-key.lua` `spec` table.
2. `docs/keymaps.md` (group entry + the keys themselves).
3. `docs/overview.md` namespace table.

### Description strings are required

Every `vim.keymap.set` call must include `desc = "..."`. which-key
displays it; the cheat sheet generation depends on it.

```lua
-- GOOD
map("n", "<leader>xx", "<cmd>Trouble diagnostics<CR>",
    { desc = "Trouble: diagnostics" })

-- BAD — no desc
map("n", "<leader>xx", "<cmd>Trouble diagnostics<CR>")
```

## Conflict checklist

Before adding the plugin, answer these:

| Question                                                  | If yes                                                                                    |
| --------------------------------------------------------- | ----------------------------------------------------------------------------------------- |
| Does it bind any of my existing `<leader>` keys?          | Remap one.                                                                                |
| Does it bind insert-mode `<Tab>` / `<CR>` / `<C-Space>`?  | Move it. nvim-cmp owns those.                                                             |
| Does it install a `BufWritePre` autocmd that formats?     | Remove — conform.nvim is the single owner.                                                |
| Does it register a `LspAttach` autocmd that sets keymaps? | Remove — `keymaps.lua` is the single owner.                                               |
| Does it add a colorscheme call?                           | Move into `kanagawa.lua` or fork the colorscheme file. Only one `colorscheme` should run. |
| Does it require a binary not in `setup.md`?               | Add a row to the table.                                                                   |
| Does it duplicate a plugin already installed?             | Pick one; remove the loser.                                                               |

## When to update vs add a file

| Situation                         | Action                                                             |
| --------------------------------- | ------------------------------------------------------------------ |
| New plugin for a distinct feature | New file under `plugins/`.                                         |
| Add a source to `nvim-cmp`        | Edit `cmp.lua`.                                                    |
| Add an LSP server                 | Edit `mason.lua` _and_ `lspconfig.lua`.                            |
| Add a formatter                   | Edit `formatter.lua` (and `mason.lua` if Mason should install it). |
| Add a treesitter parser           | Edit `treesitter.lua`.                                             |
| Add a neotest adapter             | Edit `neotest.lua` (deps + adapters list).                         |
| Add an AI prompt                  | Edit `ai.lua` (after `gen.setup`).                                 |
| Add a generic keymap              | Edit `keymaps.lua`.                                                |

## Docs you should touch when adding a plugin

The minimum:

1. **`docs/plugins.md`** — add a row to the relevant table.
2. **`docs/keymaps.md`** — if it ships keymaps.
3. **`docs/setup.md`** — if it needs an external binary.
4. **`docs/troubleshooting.md`** — if it has a known failure mode
   (Ollama-style "is the daemon running?", LazyGit-style "is
   `lazygit` on PATH?").
5. **A workflow doc** — if it changes how you'd do a workflow.

Skip these only for trivial QoL plugins with no external surface
(e.g. a colorscheme tweak).

## Style

### Lua

- 4-space indent (matches stylua default).
- Double quotes for strings (`"..."`), not single.
- Plugin spec keys aligned with `=` when it improves readability
  (see `keymaps.lua` for the established style).
- One trailing comma after every entry in a multi-line table — keeps
  diffs clean when you add an entry.

```lua
-- GOOD
opts = {
    indent  = { char = "│" },
    scope   = { enabled = true },
    exclude = {
        filetypes = { "help", "lazy" },
    },
},

-- AVOID — no trailing commas, alignment drifts
opts = {
    indent = { char = "│" },
    scope = { enabled = true }
}
```

### Comments inside plugin files

Top-of-file: 1-3 lines, what + why. Reference related files
(`Keymaps in lua/nicola/keymaps.lua`).

Inline: only when the **why** isn't obvious. Don't restate what the
code does.

```lua
-- GOOD: explains a non-obvious decision
-- <Tab> is owned by nvim-cmp / LuaSnip; use <C-y> for AI accept so
-- they never collide.
accept_keymap = "<C-y>",

-- AVOID: restates code
-- Set accept_keymap to <C-y>
accept_keymap = "<C-y>",
```

## When in doubt

- Read a sibling plugin file. Patterns repeat for a reason.
- Run `:Lazy profile` after adding — confirm startup is still fast.
- Run `:checkhealth` after adding — confirm nothing new is red.
- Use `:verbose map <key>` to debug keymap collisions.

## Removing a plugin

Don't leave commented-out plugin specs behind — `git log` is for
history. Delete the file:

```sh
rm lua/nicola/plugins/<plugin>.lua
```

Then `:Lazy clean` to remove the installed bits. Don't forget to
remove its rows from `docs/plugins.md` and any references in
workflow docs.
