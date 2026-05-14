# Go

## What's already wired

| Piece      | Provider               |
| ---------- | ---------------------- |
| Treesitter | `go`                   |
| Tests      | neotest + `neotest-go` |

LSP, formatter, and import-organization are **not** yet enabled.

## What you need to add

External binaries:

```sh
# https://go.dev/dl/
sudo pacman -S go     # or brew install go
```

Then four small edits:

### 1. `lua/nicola/plugins/mason.lua`

Add to the `mason-lspconfig` ensure_installed list:

```lua
ensure_installed = {
    -- ...
    "gopls",
},
```

And to `mason-tool-installer`:

```lua
ensure_installed = {
    -- ...
    "gofumpt",
    "goimports",
    "golangci-lint",
},
```

### 2. `lua/nicola/plugins/lspconfig.lua`

Append `"gopls"` to the `servers` list. Optional overrides:

```lua
local server_opts = {
    -- ...
    gopls = {
        settings = {
            gopls = {
                gofumpt   = true,
                staticcheck = true,
                analyses  = { unusedparams = true, shadow = true },
                hints     = {
                    assignVariableTypes  = true,
                    compositeLiteralFields = true,
                    constantValues       = true,
                    functionTypeParameters = true,
                    parameterNames       = true,
                    rangeVariableTypes   = true,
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
    go = { "goimports", "gofumpt" },
}
```

Order matters: `goimports` first (rewrites imports), `gofumpt` second
(strict gofmt superset).

### 4. (already done) treesitter

`go` is in `ensure_installed`. No change.

Then: `:Lazy sync`, `:MasonToolsInstall`, `:TSUpdate`, restart nvim.

## First file

```sh
mkdir /tmp/go-demo && cd /tmp/go-demo
go mod init demo
nvim sum.go
```

```go
package demo

func Sum(a, b int) int { return a + b }
```

```go
// sum_test.go
package demo

import "testing"

func TestSum(t *testing.T) {
    if Sum(2, 3) != 5 { t.Fatal("nope") }
}
```

`<leader>tt` runs `TestSum`. `<leader>tf` runs all tests in the file.

## Idiomatic workflow

- **Auto-imports on save**: `goimports` is wired as a formatter. Type
  `fmt.Println("x")` and on save the `fmt` import appears.
- **Run a single test**: `<leader>tt` runs the test under the cursor.
  neotest-go shells out to `go test -run TestName ./...`.
- **Find usages across the module**: `gr` opens the references list.
- **Implement an interface**: `<leader>ca` on an empty struct
  declaration — gopls offers "Implement interface ..." as a code
  action.
- **Generate stubs**: `:GoStub` (only if you add `ray-x/go.nvim`,
  see below).

### Module-vs-workspace mode

If you use Go workspaces (`go work init`), point gopls at the root:

```sh
cd repo-root
go work use ./service-a ./service-b
```

gopls picks it up automatically. No nvim-side change.

### Build tags

```go
//go:build integration
```

`gopls` honors these. To make gopls see a tagged file:

```lua
gopls = { settings = { gopls = { buildFlags = { "-tags=integration" } } } }
```

## Recommended extras

| Plugin                 | Why                                                                                         |
| ---------------------- | ------------------------------------------------------------------------------------------- |
| `ray-x/go.nvim`        | Massive grab-bag: `:GoFillStruct`, `:GoTagAdd`, `:GoImpl`, debugger integration, code lens. |
| `leoluz/nvim-dap-go`   | Step debugging via delve.                                                                   |
| `olexsmir/gopher.nvim` | Lighter alternative to go.nvim.                                                             |

## Gotchas

- **gopls eats memory on a huge module** → set
  `gopls.settings.gopls.memoryMode = "DegradeClosed"` to free memory
  when buffers close.
- **"build constraints exclude all files"** → wrong build tag or
  `GOOS`/`GOARCH`. `:lua print(vim.env.GOOS)` to check.
- **Imports get _removed_ on save** → that's `goimports` doing its
  job. Make sure you actually used the package.
- **Generics confuse some tooling** — gopls handles them, but older
  linters may not. Pin `golangci-lint` to a recent version.
- **CGo files**: `gopls` is limited around C interop. Don't expect
  great completion across the FFI boundary.
