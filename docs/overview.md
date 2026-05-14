# Configuration Overview

A 5-minute tour of how this config is wired so you can read or change
any part of it without surprise.

## Directory layout

```text
~/.config/nvim/
├── init.lua                      # Entry point. Sets leader, requires the three modules below.
├── lazy-lock.json                # Pinned plugin commits (commit this with the config).
├── lua/nicola/
│   ├── settings.lua              # vim options: numbers, indent, clipboard, WSL clipboard shim.
│   ├── lazy.lua                  # Bootstraps lazy.nvim; imports every file under plugins/.
│   ├── keymaps.lua               # All keymaps that don't need a plugin module live here.
│   └── plugins/
│       ├── ai.lua                # Local AI: llm.nvim (inline) + gen.nvim (chat).
│       ├── autopairs.lua         # Bracket / quote auto-pairing.
│       ├── bufferline.lua        # Tab-line of open buffers.
│       ├── cmp.lua               # Completion engine + sources + LuaSnip.
│       ├── colorizer.lua         # Highlights #rrggbb / rgb() inline.
│       ├── comment.lua           # `gc` / `gcc` toggle comments, TS-aware.
│       ├── dressing.lua          # Prettier vim.ui.select / vim.ui.input prompts.
│       ├── formatter.lua         # conform.nvim — format on save (single source of truth).
│       ├── gitsigns.lua          # Gutter signs + hunk preview/stage.
│       ├── harpoon.lua           # Pinned-file quick-jump.
│       ├── ide.lua               # Placeholder (returns {}). Drop future plugins here.
│       ├── indent-blankline.lua  # Indent guides + treesitter scope highlight.
│       ├── kanagawa.lua          # Colorscheme.
│       ├── lazygit.lua           # Open lazygit inside nvim.
│       ├── lspconfig.lua         # Wires every Mason-installed server.
│       ├── lualine.lua           # Statusline.
│       ├── mason.lua             # Installs LSPs / linters / formatters.
│       ├── neotest.lua           # Test runner UI + adapters.
│       ├── neotree.lua           # File tree.
│       ├── surround.lua          # ys / cs / ds — manipulate surrounding pairs.
│       ├── telescope.lua         # Fuzzy finder.
│       ├── todo-comments.lua     # Highlight TODO/FIXME/NOTE/HACK.
│       ├── toggleterm.lua        # Floating + split terminals.
│       ├── treesitter.lua        # Parsers, highlight, incremental selection.
│       ├── trouble.lua           # Diagnostic / quickfix / LSP-ref panel.
│       └── which-key.lua         # Popup that lists keys after <leader>.
└── docs/                         # You are here.
```

State that lives **outside** the repo (so `git clone` stays clean):

| Path                   | Holds                                              |
| ---------------------- | -------------------------------------------------- |
| `~/.local/share/nvim/` | Lazy.nvim installs, Mason binaries, LuaSnip cache. |
| `~/.local/state/nvim/` | Session/undo/swap/shada.                           |
| `~/.cache/nvim/`       | Compiled lua, treesitter parsers cache.            |

## Load order (what happens on startup)

1. `init.lua` sets `<leader>` and `<localleader>` to `Space`. Must be first
   so plugin keymaps register against the right leader.
2. `require("nicola.settings")` — pure vim options.
3. `require("nicola.lazy")` — bootstraps lazy.nvim and runs
   `lazy.setup("nicola.plugins")`, which auto-imports every `.lua` file in
   `lua/nicola/plugins/`.
4. `require("nicola.keymaps")` — global keymaps and the `LspAttach`
   autocmd that adds buffer-local LSP keys whenever a server attaches.

Plugins themselves are mostly lazy-loaded (event/cmd/keys triggers), so
startup is fast and most code only runs when you actually need it.

## Plugin manager: lazy.nvim

- One Lua file per plugin under `lua/nicola/plugins/`. Each file
  `return`s either a single spec table or a list of specs.
- `lazy.setup("nicola.plugins")` auto-discovers every file in that
  directory. **No central plugin list to maintain.**
- Lockfile `lazy-lock.json` pins commits so `:Lazy sync` reproduces the
  exact same versions across machines.
- `:Lazy` opens the UI; `:Lazy sync` updates, `:Lazy clean` removes
  stale, `:Lazy profile` shows what's slow.

## Key design decisions

### Single source of truth for format-on-save

`conform.nvim` (in `formatter.lua`) owns it, with `lsp_fallback = true`.
Servers that have a native formatter still work because conform falls
back to LSP when no external formatter is registered. **Do not add a
second `BufWritePre` formatter in `lspconfig.lua`** — that path was
removed deliberately.

### LSP keymaps via `LspAttach`

Buffer-local LSP keys (`gd`, `K`, `<leader>rn`, `<leader>ca`, …) are
registered once in `keymaps.lua` inside an `LspAttach` autocmd. Every
language server picks them up automatically — no per-server wiring,
no `on_attach` boilerplate.

### Mason for binaries, lspconfig for wiring

`mason.lua` only declares **what to install**. `lspconfig.lua` only
declares **how to configure**. The two lists overlap intentionally
(both name the servers) so you can grep either file and find the
truth in one place.

### AI is two plugins, not one

- **llm.nvim** uses a _base / FIM_ model for inline ghost-text
  completions as you type. FIM = fill-in-middle, the model sees the
  prefix and suffix around the cursor.
- **gen.nvim** uses an _instruct_ model for chat-style refactor /
  review / explain commands you invoke explicitly.

They're separate because the two model types use different prompt
formats. Trying to share one model gives mediocre results in both
directions.

### Keymap namespaces

Single-letter `<leader>` prefixes are deliberately grouped:

| Prefix      | Owner                             | Why                                                                                                                       |
| ----------- | --------------------------------- | ------------------------------------------------------------------------------------------------------------------------- |
| `<leader>a` | AI                                |                                                                                                                           |
| `<leader>b` | Buffers                           |                                                                                                                           |
| `<leader>c` | Code (LSP code action / sig help) |                                                                                                                           |
| `<leader>d` | Diagnostics                       |                                                                                                                           |
| `<leader>f` | Find (telescope) **and** Format   | (existing — collides intentionally; <leader>f waits for `f...` follow-up; if you press nothing, format fires after 300ms) |
| `<leader>g` | Git                               |                                                                                                                           |
| `<leader>h` | Harpoon                           |                                                                                                                           |
| `<leader>r` | Rename                            |                                                                                                                           |
| `<leader>s` | Splits                            |                                                                                                                           |
| `<leader>t` | Tests                             | (terminal moved off this prefix on purpose)                                                                               |
| `<leader>\` | Terminals                         | (split off from tests to avoid `<leader>tf` collision)                                                                    |
| `<leader>x` | Trouble                           |                                                                                                                           |

When in doubt: just press `<leader>` and which-key shows you everything.

### `<Tab>` is owned by cmp / LuaSnip

The AI plugin would happily bind `<Tab>` to accept ghost-text, which
would fight nvim-cmp's menu navigation. Instead AI accept is on `<C-y>`
(the "yes" mnemonic many Copilot users learn first). Don't move it back
without disabling the cmp `<Tab>` mapping or you'll have a bad time.

## Where to make common changes

| Want to…                                      | Edit                                                                      |
| --------------------------------------------- | ------------------------------------------------------------------------- |
| Add a vim option (line numbers, scrolloff, …) | `lua/nicola/settings.lua`                                                 |
| Add a global keymap                           | `lua/nicola/keymaps.lua`                                                  |
| Install a new LSP server                      | `lua/nicola/plugins/mason.lua` **and** `lua/nicola/plugins/lspconfig.lua` |
| Add a formatter for a new filetype            | `lua/nicola/plugins/formatter.lua`                                        |
| Add a treesitter parser                       | `lua/nicola/plugins/treesitter.lua`                                       |
| Install a new plugin                          | create a new `lua/nicola/plugins/<name>.lua`                              |
| Swap colorscheme                              | replace `lua/nicola/plugins/kanagawa.lua`                                 |
| Change AI model                               | `lua/nicola/plugins/ai.lua` (top of file)                                 |
| Add a test adapter                            | `lua/nicola/plugins/neotest.lua` (deps + adapters list)                   |
| Tweak status line                             | `lua/nicola/plugins/lualine.lua`                                          |
