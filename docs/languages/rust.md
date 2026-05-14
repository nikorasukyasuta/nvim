# Rust

## What's already wired

| Piece      | Provider                 |
| ---------- | ------------------------ |
| Treesitter | `rust`                   |
| Tests      | neotest + `neotest-rust` |

LSP and formatter are **not** yet enabled.

## What you need to add

External:

```sh
# rustup is the canonical install
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
rustup component add rust-analyzer rustfmt clippy
```

### 1. `lua/nicola/plugins/mason.lua`

Add to mason-lspconfig:

```lua
ensure_installed = {
    -- ...
    "rust_analyzer",
},
```

You can skip this if `rust-analyzer` is already on PATH via rustup
(generally preferred — rustup keeps it in sync with your toolchain).
In that case **don't** add it to mason-lspconfig at all; just wire it
in lspconfig.

### 2. `lua/nicola/plugins/lspconfig.lua`

Append `"rust_analyzer"` to `servers`. Recommended overrides:

```lua
local server_opts = {
    -- ...
    rust_analyzer = {
        settings = {
            ["rust-analyzer"] = {
                cargo = { allFeatures = true, loadOutDirsFromCheck = true },
                check = { command = "clippy" },
                procMacro = { enable = true },
                inlayHints = {
                    typeHints      = { enable = true },
                    parameterHints = { enable = true },
                    chainingHints  = { enable = true },
                },
            },
        },
    },
}
```

### 3. `lua/nicola/plugins/formatter.lua`

```lua
formatters_by_ft = {
    -- ...
    rust = { "rustfmt" },
}
```

rustfmt comes from rustup. Mason has a copy too if you prefer.

### 4. (already done) treesitter

`rust` is in `ensure_installed`. No change.

## First file

```sh
cargo new --bin /tmp/rust-demo && cd /tmp/rust-demo
nvim src/main.rs
```

```rust
fn sum(a: i32, b: i32) -> i32 { a + b }

fn main() { println!("{}", sum(2, 3)); }

#[cfg(test)]
mod tests {
    use super::*;
    #[test] fn adds() { assert_eq!(sum(2, 3), 5); }
}
```

`<leader>tt` on the `#[test]` line runs that test.

## Idiomatic workflow

- **Inlay hints** are on by default once configured — toggle with
  `:lua vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())`.
  Bind it if you toggle often.
- **Clippy on save**: `check.command = "clippy"` means rust-analyzer
  runs clippy instead of `cargo check` — slower but lints inline.
  Drop back to `"check"` if it's too slow.
- **Code actions** (`<leader>ca`) are unusually powerful in Rust:
  - "Add missing match arms" — exhaustively fills a `match` block.
  - "Wrap in Ok"/"Wrap in Some" — common quick-fixes.
  - "Implement trait" — generates trait method stubs.
  - "Inline variable" / "Extract variable".
- **Macro expansion**: `:lua vim.lsp.buf.execute_command({ command = "rust-analyzer.expandMacro" })` —
  better as `:Make` via `rustaceanvim` (see extras).
- **Run a binary**: open `Cargo.toml`, `<leader>\h` then
  `cargo run`. Or `:!cargo run`.

### Cargo workspaces

rust-analyzer reads the closest `Cargo.toml`. In a workspace, open
files from the workspace root and it'll resolve cross-crate refs
correctly. Symptom of opening from the wrong place: `gd` jumps to a
declaration in `~/.cargo/registry/...` instead of the local crate.

### `proc-macro` weirdness

If completions inside `#[derive(...)]` types feel wrong, ensure
`procMacro.enable = true` (it is in the snippet above). Some
proc-macros need to be **built first** — run `cargo check` once in
the terminal.

## Recommended extras

| Plugin                                               | Why                                                                                                                                                                                                                                                     |
| ---------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `mrcjkb/rustaceanvim`                                | The way most folks use Rust in nvim. Replaces vanilla lspconfig wiring with a richer integration (runnables, macro-expand, debug). If you adopt it, **remove** rust_analyzer from your lspconfig servers list — rustaceanvim manages the client itself. |
| `Saecki/crates.nvim`                                 | Completion + version diagnostics inside `Cargo.toml`.                                                                                                                                                                                                   |
| `mfussenegger/nvim-dap` + `vadimcn/codelldb` (Mason) | Step debugging.                                                                                                                                                                                                                                         |

## Gotchas

- **rust-analyzer indexing** is slow on first open of a large crate
  (~30 s for serde-using projects). Subsequent opens hit the cache.
- **Two rust-analyzers fighting**: rustup ships one, mason has one.
  If you install rust-analyzer in both places, lspconfig picks the
  first on PATH. Pick one source; rustup is usually better because
  it matches your toolchain.
- **"file not in any project"** when you open a single `.rs` outside
  a Cargo project → rust-analyzer needs a `Cargo.toml` parent.
  Either create one or use `rust-script`.
- **rustfmt formats vs your project's `rustfmt.toml`** — conform
  invokes `rustfmt` from the project, so the project's config wins.
- **clippy is fussy about edition** — make sure `Cargo.toml` has
  `edition = "2021"` (or newer); some lints are edition-gated.
