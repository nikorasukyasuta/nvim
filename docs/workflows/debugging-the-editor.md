# Workflow: Debugging the Editor Itself

When something in nvim — not your code — is misbehaving. Sibling to
[troubleshooting.md](../troubleshooting.md), which is symptom-driven;
this one is method-driven.

## The five commands you'll use

| Command                | When                         |
| ---------------------- | ---------------------------- |
| `:checkhealth`         | First. Always.               |
| `:Lazy`                | "Did this plugin even load?" |
| `:LspInfo` / `:LspLog` | LSP-shaped weirdness.        |
| `:messages`            | Errors flew past on startup. |
| `:verbose map <key>`   | "Who took my keybind?"       |

If you don't know where to start, run `:checkhealth` and read top to
bottom.

## Finding which file did a thing

| Question                              | Command                                     |
| ------------------------------------- | ------------------------------------------- |
| Who set this keymap?                  | `:verbose map <lhs>`                        |
| Who set this option?                  | `:verbose set <option>?`                    |
| Who defined this command?             | `:verbose command <name>`                   |
| Which autocmd fires on this event?    | `:au BufWritePre`                           |
| Where is this Lua module loaded from? | `:lua print(package.loaded["module.name"])` |

`:verbose` prefixes any command with a "last set from" trailer. It's
the single most useful nvim debugging tool.

## Reading startup time

```vim
:Lazy profile
```

Shows every plugin's load cost, sorted. If startup is >500 ms,
investigate the top entries. Goals on a modern machine:

- Total < 200 ms cold
- < 30 ms with warm caches

Heavy hitters worth checking:

- `nvim-treesitter` — should be < 20 ms; if more, you're loading
  parsers eagerly that should be lazy.
- `nvim-cmp` — should be `InsertEnter`-loaded only.
- `nvim-lspconfig` — `BufReadPre` / `BufNewFile`.

## Reproducing a bug from scratch

```sh
nvim --clean
```

Runs nvim with **no config and no plugins**. If the bug is gone, it's
something in this config. Bisect by disabling plugin files:

```sh
# rename a plugin file to disable it
mv ~/.config/nvim/lua/nicola/plugins/cmp.lua \
   ~/.config/nvim/lua/nicola/plugins/cmp.lua.off
```

`:Lazy reload` (or restart nvim) and retest.

## A plugin loads but doesn't behave

```vim
:lua = require("nvim-cmp").config
```

`=` is shorthand for `print(vim.inspect(...))`. Dumps any plugin's
runtime config. Common revelations:

- A `setup({...})` was called twice with conflicting opts.
- A keymap is set but to a different `<lhs>` than you expected.
- An option you set was overridden later in the load order.

## Lua errors mid-buffer

`E5108: Error executing lua: ...` flashes by, and you want the full
trace:

```vim
:messages
```

Last error is at the bottom. Each `^I` is a Tab character indenting a
stack frame.

## Treesitter parser issues

```vim
:checkhealth nvim-treesitter
:TSInstallInfo
:TSUpdate
```

A "Parser not found" message for a filetype means the parser failed
to compile. Need `gcc` or `cc` on PATH.

```vim
:lua print(vim.treesitter.language.add and "have add API" or "no add API")
```

Confirms the modern parser-loading API is available.

## LSP server hangs or eats CPU

```vim
:LspInfo                      " confirm it's running, get its PID
:LspLog                       " open the log buffer
```

Then in a shell:

```sh
tail -f ~/.local/state/nvim/lsp.log
```

…and reproduce. If the log is silent, the server isn't getting
requests — usually a `filetypes` mismatch. Check the server spec in
`lua/nicola/plugins/lspconfig.lua`.

If the server is healthy but eats CPU:

- `ts_ls` indexing a `node_modules` it shouldn't → add a `.gitignore`
  or `tsconfig.json` excluding `node_modules`, or set a smaller
  `root_dir`.
- `eslint` on save in a huge file → conform's format-on-save has a
  1000 ms timeout (`formatter.lua`). Raise if needed; better, disable
  eslint format-on-save and run it as a formatter only.

## "It worked yesterday"

```vim
:Lazy log
```

Shows every recent install/update. If a plugin auto-updated, roll back:

```vim
:Lazy restore <plugin>
```

…uses the version pinned in `lazy-lock.json`. Or:

```sh
cd ~/.config/nvim
git diff lazy-lock.json
```

…to see what plugin versions changed.

## A keymap stopped working

`:verbose map <C-y>` is the answer 95% of the time. The output ends
with:

```text
Last set from <path>:<line>
```

Open that file and you have your culprit.

If `:verbose map` shows nothing at all, the keymap was never set —
re-check the file you expected to set it.

## "Lua module not found"

```text
module 'foo' not found
```

Usually means lazy.nvim hasn't loaded the plugin yet. If you call
`require("foo")` at the top of a config file but the plugin's `event`
is `InsertEnter`, the call fails on startup.

Fix: move the `require` inside the plugin's `config = function() end`
or use `keys = ...` so lazy loads it before the call.

## Wipe and rebuild

When all else fails:

```sh
mv ~/.local/share/nvim ~/.local/share/nvim.bak
mv ~/.local/state/nvim ~/.local/state/nvim.bak
mv ~/.cache/nvim       ~/.cache/nvim.bak
nvim
```

Plugins reinstall, treesitter parsers recompile. Your config files
are untouched. If the problem is gone, something in the cache was
corrupt — keep the `.bak` dirs around for a day in case you need
something from them, then delete.

## Useful inspection one-liners

```vim
" Every loaded autocmd
:au

" Every loaded plugin
:lua print(vim.inspect(vim.tbl_keys(package.loaded)))

" Show the runtime path (where Vim looks for plugins / colorschemes)
:set rtp?

" Show every keymap with description containing "AI"
:Telescope keymaps      " then type AI

" Reload a single Lua module without restarting
:lua package.loaded["nicola.keymaps"] = nil; require("nicola.keymaps")
```

## When you find a bug worth filing

- nvim itself: <https://github.com/neovim/neovim/issues>
- A plugin: its repo (in plugin's `lua/nicola/plugins/<file>.lua`).
- Always include `:checkhealth` output, `nvim --version`, the plugin
  commit from `lazy-lock.json`, and a minimal `init.lua` repro
  (`nvim --clean -u repro.lua`).
