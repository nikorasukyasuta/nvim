# Lua

## What's already wired

| Piece      | Provider                                                       |
| ---------- | -------------------------------------------------------------- |
| LSP        | `lua_ls` (with the `vim` global registered, via `neodev.nvim`) |
| Treesitter | `lua`                                                          |
| Formatter  | `stylua` (via conform)                                         |

Editing this config itself is the primary use case — `neodev.nvim`
auto-supplies the full nvim API types when you're in
`~/.config/nvim/`, so completion + hover work for things like
`vim.keymap.set`, `vim.api.*`, etc.

## What you need to add

Nothing. Optional: drop a `.stylua.toml` in your project to control
formatting:

```toml
column_width = 100
line_endings = "Unix"
indent_type  = "Spaces"
indent_width = 4
quote_style  = "AutoPreferDouble"
call_parentheses = "Always"
```

Without one, conform invokes stylua with defaults.

## First file

```sh
nvim ~/scratch/hello.lua
```

```lua
local function greet(name)
    return ("hello, %s"):format(name)
end

print(greet("world"))
```

Run with `:!lua %` from inside nvim, or `<leader>\h` to open a
terminal and `lua hello.lua`.

For Neovim Lua specifically:

```lua
-- e.g. quickly try something
:lua = vim.api.nvim_list_bufs()
```

The `=` prefix is shorthand for `print(vim.inspect(...))`.

## Idiomatic workflow

### Editing the nvim config

- **`neodev.nvim`** is wired in `lspconfig.lua`. When you open a file
  under `~/.config/nvim/`, `lua_ls` picks up the nvim runtime types
  automatically. `vim.keymap.set<Tab>` → completion knows the
  signature.
- **Reload a Lua module without restarting** nvim — handy for
  iterating on config:

  ```vim
  :lua package.loaded["nicola.keymaps"] = nil; require("nicola.keymaps")
  ```

- **Try an expression**: `:lua = require("nvim-cmp").config` —
  dumps the table.

### Plain Lua projects

- `lua_ls` reads `.luarc.json` for project-scoped settings. Useful
  fields:

  ```json
  {
    "runtime.version": "LuaJIT",
    "diagnostics.globals": ["vim", "describe", "it", "before_each"],
    "workspace.library": ["${3rd}/luv/library"]
  }
  ```

- For "Love2D" / "OpenResty" projects, set `runtime.version` and add
  the appropriate `workspace.library` entries.

### Format on save

stylua runs on every `:w`. To temporarily disable:

```vim
:lua require("conform").format({ async = false, formatters = {} })
```

…or comment out the line in `formatter.lua` and `:source $MYVIMRC`.

## Recommended extras

| Plugin                  | Why                                                                                                |
| ----------------------- | -------------------------------------------------------------------------------------------------- |
| `folke/lazydev.nvim`    | Successor to neodev; even better completion for plugin authors. Swap in if you're writing plugins. |
| `nvim-lua/plenary.nvim` | Already installed. Useful test runner: `plenary.busted`.                                           |
| `lewis6991/hover.nvim`  | Multi-source hover (LSP + plugin docs).                                                            |

## Gotchas

- **`undefined global 'vim'`** outside `~/.config/nvim/`: `lua_ls`
  doesn't know it's nvim Lua. Add a `.luarc.json` with
  `diagnostics.globals: ["vim"]`, or open the file from inside
  nvim's config dir.
- **stylua disagrees with itself across versions** — pin stylua via
  Mason; don't mix system + mason installs.
- **`:source $MYVIMRC` doesn't reload plugin files** — those are
  cached by `require`. Use the `package.loaded[name] = nil` trick.
- **Tabs vs spaces** — vim's `expandtab` is on (settings.lua) but
  stylua's default is also spaces; agreement is intentional. Don't
  override to tabs without changing both.
