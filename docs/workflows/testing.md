# Workflow: Testing

Powered by **neotest** plus per-language adapters. The same keymaps and
UI work across JS/TS (jest), Python (pytest), Go, and Rust.

## At a glance

| Key          | Action                                           |
| ------------ | ------------------------------------------------ |
| `<leader>tt` | Run nearest test                                 |
| `<leader>tf` | Run all tests in current file                    |
| `<leader>td` | Debug nearest test (needs `nvim-dap`; see below) |
| `<leader>tl` | Re-run the last run                              |
| `<leader>ts` | Toggle summary panel (tree of all tests)         |
| `<leader>to` | Output in a floating window                      |
| `<leader>tO` | Output in a bottom split panel                   |
| `<leader>tx` | Stop the currently running tests                 |

Status appears as gutter signs and virtual text next to each test:

| Sign | Meaning                  |
| ---- | ------------------------ |
| ``   | Passed                   |
| ``   | Running                  |
| ``   | Failed                   |
| ``   | Skipped                  |
| ``   | Unknown / not discovered |

## The summary panel

`<leader>ts` opens a tree of every test the adapter discovered. Inside:

| Key       | Action                        |
| --------- | ----------------------------- |
| `<CR>`    | Expand / collapse node        |
| `r`       | Run node                      |
| `d`       | Debug node                    |
| `o`       | Show output for node          |
| `e`       | Expand all                    |
| `m`       | Mark for batch                |
| `R`       | Run all marked                |
| `J` / `K` | Next / prev failed            |
| `w`       | Watch (re-run on file change) |
| `i`       | Jump to test source           |
| `u`       | Stop                          |

## Reading failure output

When a test fails:

1. The cursor line gets a red sign + virtual-text reason.
2. `<leader>to` pops a float with the captured stdout/stderr.
3. `<leader>tO` opens it as a persistent bottom panel — great when
   running a whole file's worth of tests.

If a panic / traceback contains file paths, they're clickable (`gf`)
or jump with `:cnext` via the quickfix integration:

```vim
:lua require("neotest").output.open({ open_win = function(opts) end })
```

## Per-language notes

### JavaScript / TypeScript (jest)

- Adapter: `nvim-neotest/neotest-jest`.
- Runs: `npx jest --no-coverage <path>` by default.
- Convention: tests live in `*.test.{js,ts,jsx,tsx}` or under
  `__tests__/`.
- Vitest is **not** wired. If your project uses vitest, add
  `marilari88/neotest-vitest` to `neotest.lua` and add it to the
  `adapters` list.

### Python (pytest)

- Adapter: `nvim-neotest/neotest-python`.
- Runs: `pytest` (must be on PATH; `pip install pytest` per venv).
- Convention: `test_*.py`, `*_test.py`, classes `Test*`, functions
  `test_*`.
- `unittest` runner: change `runner = "pytest"` to `"unittest"` in
  `neotest.lua`.

### Go

- Adapter: `nvim-neotest/neotest-go`.
- Runs: `go test ./...` scoped to the file / test.
- Convention: `*_test.go`, functions `func TestXxx(t *testing.T)`.

### Rust

- Adapter: `rouge8/neotest-rust`.
- Runs: `cargo test`.
- Convention: `#[test]` functions and `tests/` integration files.

## Watch mode

In the summary panel, hit `w` on any node. Neotest re-runs that node
every time you save a related file. Press `w` again to stop watching.

Watch mode + a vertical split summary on the right is the closest
thing to "Wallaby" you'll get for free.

## Debugging tests

`<leader>td` runs a test under the DAP (Debug Adapter Protocol)
strategy. **This config does not ship nvim-dap.** To enable:

1. Add a new plugin file `lua/nicola/plugins/dap.lua`:

   ```lua
   return {
       "mfussenegger/nvim-dap",
       dependencies = {
           "rcarriga/nvim-dap-ui",
           "nvim-neotest/nvim-nio",
           "mfussenegger/nvim-dap-python",
       },
       config = function()
           local dap, dapui = require("dap"), require("dapui")
           dapui.setup()
           dap.listeners.before.attach.dapui_config = function() dapui.open() end
           dap.listeners.before.launch.dapui_config = function() dapui.open() end
       end,
   }
   ```

2. `:Lazy sync` → install language-specific DAP servers via Mason
   (`:MasonInstall debugpy js-debug-adapter delve codelldb`).
3. `<leader>td` from inside a test will now drop into the debugger.

## Adding a new language adapter

```lua
-- in lua/nicola/plugins/neotest.lua, append to `dependencies`:
"andythigpen/nvim-coverage",  -- or whichever new adapter
-- and to `adapters`:
require("neotest-vitest"),
```

`:Lazy sync` → restart nvim.

## Tips

- **"Nothing runs."** Confirm the underlying runner works in a
  terminal: `npx jest path/to/file`, `pytest path/to/file::TestX`,
  etc. Neotest can't run what the runner itself can't find.
- **Mono-repo with multiple package.jsons:** jest will pick the
  closest `package.json` from the test file. If you need a custom
  `cwd`, edit the jest adapter setup in `neotest.lua`.
- **Long output truncated** in the float? Use `<leader>tO` instead —
  the split panel scrolls.
- **Output goes by too fast in CI-style runs:** mark all tests
  (`m`...`m`) then `R` to run them in one go and review afterward.
