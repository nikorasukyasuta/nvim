# Zig

## What's already wired

Nothing yet. Zig isn't in mason, lspconfig, formatter, or treesitter.

## What you need to add

External:

```sh
# Arch
sudo pacman -S zig zls
# macOS
brew install zig zls
# Or grab the latest from https://ziglang.org/download/
#   and the matching zls from https://github.com/zigtools/zls/releases
```

**Important:** `zls` is versioned to track Zig. If you upgrade Zig,
upgrade zls to the matching tag or you'll see strange parse errors.

### 1. `lua/nicola/plugins/mason.lua`

Mason can install `zls` if your distro doesn't ship it. Add to
mason-lspconfig ensure_installed:

```lua
ensure_installed = {
    -- ...
    "zls",
},
```

Skip this if you installed `zls` via your distro / matching it
manually to Zig.

### 2. `lua/nicola/plugins/lspconfig.lua`

Append `"zls"` to `servers`. Optional overrides:

```lua
local server_opts = {
    -- ...
    zls = {
        settings = {
            zls = {
                enable_inlay_hints           = true,
                enable_snippets              = true,
                warn_style                   = true,
                enable_autofix               = true,
                semantic_tokens              = "full",
                inlay_hints_show_builtin     = true,
            },
        },
    },
}
```

### 3. `lua/nicola/plugins/formatter.lua`

Zig's compiler doubles as its formatter (`zig fmt`):

```lua
formatters_by_ft = {
    -- ...
    zig = { "zigfmt" },
}
```

`zigfmt` is conform.nvim's built-in alias that shells out to
`zig fmt -`. No extra binary needed beyond Zig itself.

### 4. `lua/nicola/plugins/treesitter.lua`

Add the parser:

```lua
ensure_installed = {
    -- ...
    "zig",
},
```

Then `:TSUpdate zig`.

## First file

```sh
mkdir /tmp/zig-demo && cd /tmp/zig-demo
zig init-exe
nvim src/main.zig
```

```zig
const std = @import("std");

pub fn sum(a: i32, b: i32) i32 { return a + b; }

pub fn main() !void {
    const stdout = std.io.getStdOut().writer();
    try stdout.print("{d}\n", .{sum(2, 3)});
}

test "sum adds" {
    try std.testing.expectEqual(@as(i32, 5), sum(2, 3));
}
```

Build & test from a toggleterm:

```sh
<leader>\h
zig build run
zig build test
```

Or `zig test src/main.zig` to run the embedded `test` blocks directly.

## Idiomatic workflow

- **Tests live next to code** as `test "..." { ... }` blocks. There's
  no neotest adapter for Zig at the moment; use `:!zig test %` or
  bind it:

  ```lua
  map("n", "<leader>tz", "<cmd>!zig test %<CR>", opts("Zig: test file"))
  ```

- **`build.zig` is Zig** — same language, same LSP. Edit it in nvim
  like any other Zig file.
- **Inlay hints** show inferred types and `comptime` results. Toggle:

  ```vim
  :lua vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
  ```

- **Error traces**: when a test fails, `zig` prints colored stack
  frames with file:line. They're clickable with `gf` if you have the
  cursor on the path.

### `comptime` and the LSP

Most LSPs work at the type level. zls additionally evaluates many
`comptime` expressions, so hover (`K`) on a `comptime`-derived value
often shows the actual computed value, not just its type. This is a
genuinely unique nvim experience.

### The cache

```text
zig-cache/
zig-out/
```

Add to `.gitignore`. zls also creates a small DB; on weirdness,
`:LspRestart` is usually enough.

## Recommended extras

| Plugin                                  | Why                                                                                                                                                                                  |
| --------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `ziglang/zig.vim`                       | Adds extra ftdetect / syntax niceties beyond treesitter, but conflicts with `zig.vim`'s auto-format on save — set `let g:zig_fmt_autosave = 0` in your config to let conform own it. |
| `mfussenegger/nvim-dap` + `lldb-vscode` | Step debugging.                                                                                                                                                                      |

## Gotchas

- **zls version mismatch** with Zig is the #1 issue. Always
  install/upgrade them together. `zig version` and `zls --version`
  should be the same major/minor.
- **No semantic highlight in error-recovery regions** — if zls can't
  parse the file, treesitter still highlights but you lose semantic
  tokens. Fix the parse error first.
- **`zig fmt` is opinionated and non-configurable.** Don't fight it;
  no `.zigfmt` config exists.
- **Top-level decl ordering matters less than C** but more than Rust
  — zls won't always reorder for you on rename.
- **The language evolves fast.** Pin Zig in your project's CI;
  expect breaking changes between minor versions until 1.0.
