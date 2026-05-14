# Plugin Reference

Every installed plugin in one place. Configuration file in
`lua/nicola/plugins/<name>.lua` unless noted.

## Core & UI

| Plugin                    | Repo                                | Role                                                                |
| ------------------------- | ----------------------------------- | ------------------------------------------------------------------- |
| **lazy.nvim**             | folke/lazy.nvim                     | Plugin manager. Auto-loads everything under `plugins/`.             |
| **kanagawa.nvim**         | rebelot/kanagawa.nvim               | Colorscheme (dragon variant).                                       |
| **lualine.nvim**          | nvim-lualine/lualine.nvim           | Status line.                                                        |
| **bufferline.nvim**       | akinsho/bufferline.nvim             | Buffer tab bar.                                                     |
| **dressing.nvim**         | stevearc/dressing.nvim              | Pretty `vim.ui.select` / `vim.ui.input` (rename, code-action menu). |
| **nvim-web-devicons**     | nvim-tree/nvim-web-devicons         | Filetype icons (Nerd Font).                                         |
| **nui.nvim**              | MunifTanjim/nui.nvim                | UI primitive library (used by neo-tree).                            |
| **plenary.nvim**          | nvim-lua/plenary.nvim               | Async + utility library (used by half the ecosystem).               |
| **which-key.nvim**        | folke/which-key.nvim                | Popup that lists keys after a prefix.                               |
| **indent-blankline.nvim** | lukas-reineke/indent-blankline.nvim | Indent guides + TS scope highlight.                                 |
| **nvim-colorizer.lua**    | norcalli/nvim-colorizer.lua         | Highlights `#rrggbb` inline.                                        |

## Editing

| Plugin                            | Repo                                        | Role                                                    |
| --------------------------------- | ------------------------------------------- | ------------------------------------------------------- |
| **nvim-autopairs**                | windwp/nvim-autopairs                       | Auto-close brackets, quotes, tags.                      |
| **nvim-surround**                 | kylechui/nvim-surround                      | Add/change/delete surrounding pairs (`ys`, `cs`, `ds`). |
| **Comment.nvim**                  | numToStr/Comment.nvim                       | `gc` / `gcc` toggle, TS-aware comment strings.          |
| **nvim-ts-context-commentstring** | JoosepAlviste/nvim-ts-context-commentstring | Picks the right comment style inside JSX / Vue / etc.   |
| **todo-comments.nvim**            | folke/todo-comments.nvim                    | Highlights TODO/FIXME/NOTE/HACK/WARN/PERF.              |

## Navigation

| Plugin             | Repo                          | Role                                    |
| ------------------ | ----------------------------- | --------------------------------------- |
| **telescope.nvim** | nvim-telescope/telescope.nvim | Fuzzy finder (files, grep, buffers, …). |
| **neo-tree.nvim**  | nvim-neo-tree/neo-tree.nvim   | File explorer.                          |
| **harpoon** (v2)   | ThePrimeagen/harpoon          | Pinned-file quick-jump.                 |

## LSP, completion, snippets

| Plugin                        | Repo                                      | Role                                                   |
| ----------------------------- | ----------------------------------------- | ------------------------------------------------------ |
| **mason.nvim**                | williamboman/mason.nvim                   | Install LSPs/linters/formatters as binaries.           |
| **mason-lspconfig.nvim**      | williamboman/mason-lspconfig.nvim         | Bridge mason ↔ lspconfig.                              |
| **mason-tool-installer.nvim** | WhoIsSethDaniel/mason-tool-installer.nvim | Ensures CLI tools (prettier, stylua, …) are installed. |
| **nvim-lspconfig**            | neovim/nvim-lspconfig                     | Server config presets.                                 |
| **neodev.nvim**               | folke/neodev.nvim                         | Lua-language-server setup for editing nvim configs.    |
| **nvim-cmp**                  | hrsh7th/nvim-cmp                          | Completion engine.                                     |
| **cmp-nvim-lsp**              | hrsh7th/cmp-nvim-lsp                      | LSP source.                                            |
| **cmp-buffer**                | hrsh7th/cmp-buffer                        | Buffer-word source.                                    |
| **cmp-path**                  | hrsh7th/cmp-path                          | Filesystem path source.                                |
| **cmp-cmdline**               | hrsh7th/cmp-cmdline                       | `:` / `/` cmdline source.                              |
| **cmp_luasnip**               | saadparwaiz1/cmp_luasnip                  | Snippets as cmp source.                                |
| **LuaSnip**                   | L3MON4D3/LuaSnip                          | Snippet engine.                                        |
| **friendly-snippets**         | rafamadriz/friendly-snippets              | Big snippet collection.                                |
| **lspkind.nvim**              | onsails/lspkind.nvim                      | Icons in the cmp menu.                                 |

## Treesitter

| Plugin              | Repo                            | Role                                                  |
| ------------------- | ------------------------------- | ----------------------------------------------------- |
| **nvim-treesitter** | nvim-treesitter/nvim-treesitter | Parsers + highlight + indent + incremental selection. |
| **nvim-ts-autotag** | windwp/nvim-ts-autotag          | Auto-close / rename HTML/JSX tags.                    |

## Git

| Plugin            | Repo                    | Role                                     |
| ----------------- | ----------------------- | ---------------------------------------- |
| **gitsigns.nvim** | lewis6991/gitsigns.nvim | Gutter signs, hunk preview/stage, blame. |
| **lazygit.nvim**  | kdheepak/lazygit.nvim   | Open lazygit in a floating window.       |

## Formatting & diagnostics

| Plugin           | Repo                  | Role                                       |
| ---------------- | --------------------- | ------------------------------------------ |
| **conform.nvim** | stevearc/conform.nvim | Format-on-save (single source of truth).   |
| **trouble.nvim** | folke/trouble.nvim    | Pretty diagnostic / quickfix / refs panel. |

## Terminal

| Plugin              | Repo                    | Role                                      |
| ------------------- | ----------------------- | ----------------------------------------- |
| **toggleterm.nvim** | akinsho/toggleterm.nvim | Float / split terminals, dedicated REPLs. |

## Testing

| Plugin                 | Repo                            | Role                              |
| ---------------------- | ------------------------------- | --------------------------------- |
| **neotest**            | nvim-neotest/neotest            | Language-agnostic test runner UI. |
| **nvim-nio**           | nvim-neotest/nvim-nio           | Async primitives neotest needs.   |
| **FixCursorHold.nvim** | antoinemadec/FixCursorHold.nvim | Workaround neotest depends on.    |
| **neotest-jest**       | nvim-neotest/neotest-jest       | JS / TS adapter.                  |
| **neotest-python**     | nvim-neotest/neotest-python     | Pytest / unittest adapter.        |
| **neotest-go**         | nvim-neotest/neotest-go         | Go test adapter.                  |
| **neotest-rust**       | rouge8/neotest-rust             | `cargo test` adapter.             |

## AI

| Plugin       | Repo                 | Role                                                 |
| ------------ | -------------------- | ---------------------------------------------------- |
| **llm.nvim** | huggingface/llm.nvim | Inline ghost-text completion via Ollama (FIM).       |
| **gen.nvim** | David-Kunz/gen.nvim  | Chat / refactor / explain via Ollama instruct model. |

## Custom (internal) plugins

These live under `lua/nicola/tools/` rather than being installed from
GitHub. Loaded directly via `require("nicola.tools")` in `init.lua`.

| Module        | File                  | Commands                                                               | Role                                                                                                                   |
| ------------- | --------------------- | ---------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------- |
| **cheats**    | `tools/cheats.lua`    | `:NicolaCheats`                                                        | Floating-window keymap cheatsheet, filterable, reads live nvim state.                                                  |
| **navigator** | `tools/navigator.lua` | `:NicolaEdit`, `:NicolaReload`                                         | Telescope picker over this config; `<C-r>` reloads a module, `<C-d>` jumps to the sibling doc.                         |
| **scratch**   | `tools/scratch.lua`   | `:NicolaScratch`, `:NicolaScratchList`                                 | Per-project floating markdown scratchpad, persisted to `~/.local/share/nvim/scratch/`.                                 |
| **ailog**     | `tools/ailog.lua`     | `:NicolaAILog`, `:NicolaAILogList`, `:NicolaAISearch`, `:NicolaAINote` | Auto-logs every `:Gen` invocation (filename, filetype, selection) to `~/.local/share/nvim/ai-log/<project>/<date>.md`. |

See `:help nicola-tools` for the full reference.

## Removed / placeholder

| Plugin    | Role                                                  |
| --------- | ----------------------------------------------------- |
| `ide.lua` | Returns `{}`. Reserved for future "IDE-feel" plugins. |

---

## What's intentionally NOT installed

If you reach for these later, here are the gaps and the reasoning:

| Want                           | Add                                                                                                                                           |
| ------------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------- |
| Debugger                       | `mfussenegger/nvim-dap` + `rcarriga/nvim-dap-ui` (left out to keep startup snappy; neotest already supports a `dap` strategy when you add it) |
| Project / session manager      | `folke/persistence.nvim` or `Shatur/neovim-session-manager`                                                                                   |
| Refactor automation beyond LSP | `ThePrimeagen/refactoring.nvim`                                                                                                               |
| Database UI                    | `kristijanhusak/vim-dadbod-ui`                                                                                                                |
| Markdown preview               | `iamcco/markdown-preview.nvim`                                                                                                                |
| Rest client                    | `rest-nvim/rest.nvim`                                                                                                                         |
| Better diff                    | `sindrets/diffview.nvim` (pairs nicely with gitsigns)                                                                                         |
| Pretty notifications           | `rcarriga/nvim-notify` + `folke/noice.nvim`                                                                                                   |
| Project-wide search/replace    | `nvim-pack/nvim-spectre`                                                                                                                      |

Each fits into the existing structure — drop a new file under
`lua/nicola/plugins/` and it's picked up automatically.
