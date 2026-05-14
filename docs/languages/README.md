# Per-Language Quick-Starts

What's wired by default for each language, what you still need to
install/add, and the idiomatic workflow once everything's in place.

## Current status

| Language                    | LSP wired           | Treesitter            | Formatter                | Tests adapter    | Status                                |
| --------------------------- | ------------------- | --------------------- | ------------------------ | ---------------- | ------------------------------------- |
| [TypeScript](typescript.md) | `ts_ls` ✓           | `typescript`, `tsx` ✓ | `prettier` ✓             | `jest` ✓         | **Ready**                             |
| [JavaScript](javascript.md) | `ts_ls`, `eslint` ✓ | `javascript` ✓        | `prettier`, `eslint_d` ✓ | `jest` ✓         | **Ready**                             |
| [Lua](lua.md)               | `lua_ls` ✓          | `lua` ✓               | `stylua` ✓               | —                | **Ready**                             |
| [Go](go.md)                 | —                   | `go` ✓                | —                        | `neotest-go` ✓   | Add `gopls`, `gofumpt`                |
| [Rust](rust.md)             | —                   | `rust` ✓              | —                        | `neotest-rust` ✓ | Add `rust-analyzer`, `rustfmt`        |
| [C](c.md)                   | —                   | `c` ✓                 | —                        | —                | Add `clangd`, `clang-format`          |
| [Zig](zig.md)               | —                   | —                     | —                        | —                | Add `zls`, `zigfmt`, treesitter `zig` |

"Ready" means you can open a file of that type _right now_ and get
completion, navigation, format-on-save. The others need the snippets
described in each guide pasted into `mason.lua`, `lspconfig.lua`,
`formatter.lua`, `treesitter.lua`.

## Pattern: enabling a new language

Adding any language follows the same four-step recipe — the guides
just fill in the details:

1. **Mason** — install the LSP and formatter binaries.
   Edit `lua/nicola/plugins/mason.lua`:

   ```lua
   ensure_installed = { ..., "<server-name>" },         -- in mason-lspconfig setup
   -- and
   ensure_installed = { ..., "<formatter-name>" },     -- in mason-tool-installer setup
   ```

2. **lspconfig** — wire the server.
   Edit `lua/nicola/plugins/lspconfig.lua`:

   ```lua
   local servers = { ..., "<server-name>" }
   ```

   Add a `server_opts.<name> = {...}` entry only if you need overrides.

3. **conform** — register the formatter.
   Edit `lua/nicola/plugins/formatter.lua`:

   ```lua
   formatters_by_ft = {
       ...,
       <filetype> = { "<formatter>" },
   }
   ```

4. **treesitter** — add the parser (usually already on the list).
   Edit `lua/nicola/plugins/treesitter.lua`:

   ```lua
   ensure_installed = { ..., "<lang>" },
   ```

After all four: `:Lazy sync && :MasonToolsInstall && :TSUpdate` and
restart nvim. Open a file of that type and run `:LspInfo` /
`:ConformInfo` to confirm.

## Conventions inside each guide

Every guide below uses the same sections so you can skim:

- **What's already wired** — boilerplate I don't repeat.
- **What you need to add** — the diff to apply.
- **First file** — minimal "hello, world" so you can verify.
- **Idiomatic workflow** — what's unique about this language in nvim.
- **Recommended extras** — language-specific plugins to consider.
- **Gotchas** — known pain points.
