# Troubleshooting

Symptoms → first thing to check. If something here is wrong or missing,
patch the entry rather than relying on memory.

## Diagnostic commands worth knowing

| Command                   | Tells you                                                       |
| ------------------------- | --------------------------------------------------------------- |
| `:checkhealth`            | Master health check for nvim + every plugin that registers one. |
| `:checkhealth lazy`       | Plugin manager status.                                          |
| `:checkhealth mason`      | Whether Mason can write to its install dir, which tools failed. |
| `:checkhealth treesitter` | Parser install state, compiler available.                       |
| `:Lazy log`               | What lazy.nvim last tried to do and how it went.                |
| `:LspInfo`                | Which servers are attached / configured / running.              |
| `:LspLog`                 | Server-side errors (last lines are most useful).                |
| `:Mason`                  | Install/update LSPs / linters / formatters.                     |
| `:ConformInfo`            | Formatters available for the current buffer.                    |
| `:Neotest summary`        | Why a test discovery failed.                                    |
| `:messages`               | Recent vim/lua messages (errors fly past on startup).           |
| `:verbose map <key>`      | Which file last set a keymap.                                   |

---

## Startup is slow

1. `:Lazy profile` — sort by load time. The first entry is the culprit.
2. Check that plugins you don't need at boot have `event = "VeryLazy"`,
   `cmd = ...`, or `keys = ...` so they lazy-load.
3. `lualine`, `bufferline`, and `which-key` should all be on
   `VeryLazy`. They are by default in this config.

## A plugin didn't install / failed to build

```vim
:Lazy log
:Lazy clean
:Lazy sync
```

Treesitter parser failures almost always mean **no C compiler**.
Install `gcc` / `clang` (`base-devel` on Arch, Xcode CLI on macOS) and
re-run `:TSUpdate`.

LuaSnip's `make install_jsregexp` failing is fine — it falls back to a
slower pure-lua regex. Install `make` + `gcc` if you want the C version.

## LSP isn't attaching

```vim
:LspInfo
```

- **"No LSP configured for this filetype"** → add the server to
  `mason.lua` (`ensure_installed`) **and** to `lspconfig.lua`
  (`servers` list). Both must mention it.
- **Server listed but not running** → `:LspLog` shows what crashed.
  Common cause: the server binary isn't on PATH. `:Mason` then `i`
  reinstall, or open `:Mason` to confirm the green check.
- **`tsserver` not found** → it was renamed to `ts_ls`. This config
  already uses the new name; if you forked an older copy, update both
  `mason.lua` and `lspconfig.lua`.

## Completion popup never appears

1. Open any file and confirm `:LspInfo` shows an attached client.
2. Type ≥ 1 char in insert mode. By default the popup needs at least
   one character (it does _not_ trigger from nothing — that's intentional).
3. Force it with `<C-Space>`.
4. If still nothing: `:Lazy load nvim-cmp` to confirm it's loaded.

## `<Tab>` does the wrong thing

`<Tab>` is bound to:

1. Next cmp menu item (when popup is visible)
2. Expand / jump LuaSnip (when in a snippet)
3. Otherwise fall back to literal Tab.

It is **not** bound to "accept AI ghost-text" — that's `<C-y>`. If you
moved the AI accept_keymap back to `<Tab>` in `ai.lua`, you'll get the
old behavior where cmp and AI fight. Don't.

## Format-on-save runs twice / cursor jumps

You added a `BufWritePre` formatter somewhere. The intended owner is
**conform.nvim** (set via `format_on_save = {...}` in
`lua/nicola/plugins/formatter.lua`) with `lsp_fallback = true`. Search
for `BufWritePre` and `vim.lsp.buf.format` outside that file and remove.

## AI never suggests / `:checkhealth llm` complains

1. Ollama not running:

   ```sh
   curl -s http://localhost:11434/api/tags
   ```

   Empty / refused → `ollama serve &` or `systemctl --user start ollama`.

2. Model not pulled:

   ```sh
   ollama list
   ollama pull qwen2.5-coder:1.5b-base
   ```

3. Wrong model name: open `lua/nicola/plugins/ai.lua` and confirm
   `FIM_MODEL` matches a name in `ollama list`.
4. Cursor sat on whitespace: llm.nvim only fires from a non-empty
   prefix. Type a char first.
5. Toggle off accidentally: `<leader>at` toggles auto-suggest.

## AI suggestion replaces my snippet / cmp pick

The popup and the ghost-text both want to be "the suggestion". This
config keeps them separate by:

- Disabling cmp's own ghost-text (`experimental.ghost_text = false`).
- Putting AI accept on `<C-y>`, not `<Tab>`.

If both still fire, you probably have `cmp.setup({ experimental =
{ ghost_text = true } })` somewhere new. Set it back to `false`.

## `:Gen` says "command not found" or hangs

`gen.nvim` shells out to `curl`. Make sure `curl` is on PATH. Hang
usually means the chosen instruct model is huge and CPU-only —
either:

- pull a smaller one and update `INSTRUCT_MODEL` in `ai.lua`, or
- wait it out the first time (the model loads into RAM/VRAM the first
  call, subsequent calls are fast).

## Telescope live grep returns nothing

Telescope shells out to `rg`. Install ripgrep. `:checkhealth telescope`
also tells you.

## Files I expect to see in neo-tree are hidden

`filtered_items.hide_gitignored = true` is on. Press `H` inside the
tree to toggle. To hide _fewer_ things by default, edit
`lua/nicola/plugins/neotree.lua` and set `hide_gitignored = false`.

## Tests don't appear in `<leader>ts` summary

1. `:Neotest summary` shows the panel; if it's empty, neotest
   couldn't discover tests.
2. Most adapters need files named per convention:
   - jest: `*.test.{js,ts,jsx,tsx}` or `__tests__/...`
   - pytest: `test_*.py` / `*_test.py`
   - go: `*_test.go`
   - rust: `tests/` or `#[cfg(test)] mod tests`
3. Check the adapter is _registered_ in `neotest.lua`'s `adapters`
   list. The plugin alone in `dependencies` isn't enough.
4. Per-project config (jest, pytest, …) must let the runner find the
   tests. Run the underlying command in a terminal to confirm:
   `npx jest path/to/file` / `pytest path/to/file`.

## Clipboard doesn't sync (WSL)

`settings.lua` already shells out to `win32yank.exe`. If `:set clipboard?`
shows `unnamedplus` but copy/paste doesn't reach Windows:

```sh
which win32yank.exe
```

Install with `scoop install win32yank` on Windows side and make sure
the path is reachable from WSL. Restart nvim.

## Random "module 'X' not found" after pulling a config update

```vim
:Lazy sync
```

A new plugin was added; lazy.nvim needs to clone it.

## Reset to a clean state

If you really want to start fresh **without** losing your config:

```sh
rm -rf ~/.local/share/nvim ~/.local/state/nvim ~/.cache/nvim
```

Next `nvim` reinstalls everything from `lazy-lock.json`.
