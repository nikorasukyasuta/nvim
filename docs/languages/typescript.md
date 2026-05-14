# TypeScript

## What's already wired

| Piece                       | Provider                        |
| --------------------------- | ------------------------------- |
| LSP                         | `ts_ls` (formerly tsserver)     |
| Lint / autofix LSP          | `eslint`                        |
| Treesitter                  | `typescript`, `tsx`             |
| Formatter                   | `prettier` (via conform)        |
| Tests                       | neotest + `neotest-jest`        |
| Auto-close JSX tags         | `nvim-ts-autotag` (treesitter)  |
| Comment style in JSX        | `nvim-ts-context-commentstring` |
| Tailwind class IntelliSense | `tailwindcss` LSP               |

You can open any `.ts` / `.tsx` file _right now_ and get completion,
go-to-def, rename, format-on-save, and inline AI suggestions.

## What you need to add

Nothing. `npx` (Node) must be on PATH for jest to run via neotest.

## First file

```sh
mkdir /tmp/ts-demo && cd /tmp/ts-demo
npm init -y && npm i -D typescript jest @types/jest ts-jest
npx tsc --init
echo '{"transform":{"^.+\\.tsx?$":"ts-jest"}}' > jest.config.json
nvim src/sum.ts
```

```ts
// src/sum.ts
export const sum = (a: number, b: number) => a + b;
```

```ts
// src/sum.test.ts
import { sum } from "./sum";
test("adds", () => {
  expect(sum(2, 3)).toBe(5);
});
```

In `sum.test.ts`: `<leader>tt` runs the nearest test, `<leader>tf`
runs the whole file.

## Idiomatic workflow

- **Imports**: after typing a symbol, `<leader>ca` → "Add missing
  imports" / "Organize imports". This is the single most useful TS
  code action.
- **Rename** across the project: `<leader>rn`. Works for variables,
  functions, types, and exported symbols.
- **Type at cursor**: `K` hovers the inferred type. For deep types,
  press `K` again to enter the floating window and scroll.
- **Find references**: `gr` → telescope picker of every usage.
- **Quick-fix lint errors**: `<leader>ca` on a red squiggle. ESLint
  exposes `--fix` as a code action.

### tsconfig and monorepos

`ts_ls` uses the closest `tsconfig.json` as the project root. In a
monorepo:

- Each package's `tsconfig.json` is its own LSP root.
- If a package re-exports types from another local package, make sure
  there's a `references` entry in `tsconfig.json` or the LSP won't
  see across the boundary.
- For large repos consider `typescript.tsserver.experimental.enableProjectDiagnostics`
  in the server settings (server_opts) — be aware of memory cost.

### Prettier vs ESLint conflict

This config runs **prettier on save** (conform) and uses **eslint as
an LSP** (for errors/code-actions, not for formatting). If your
project's ESLint config has formatting rules that disagree with
prettier, you'll see prettier's output get re-linted into red.

Fix one of these ways:

1. Add `eslint-config-prettier` to your project and extend it last.
2. Make ESLint format-on-save instead:

   ```lua
   -- in lua/nicola/plugins/formatter.lua
   typescript = { "eslint_d", "prettier" },
   ```

   `eslint_d` runs first (autofix), prettier runs second (final
   pass). Note: `eslint_d` is already installed via
   `mason-tool-installer`.

### React / JSX

`tsx` is in the treesitter parser list. Auto-close tags work out of
the box — type `<div>` and `</div>` appears.

Rename a tag with `cst<section>` — changes both opening and closing.

For Tailwind class autocomplete, the `tailwindcss` LSP is already
configured. It activates when it finds a `tailwind.config.{js,ts}`.

## Recommended extras

| Plugin                              | Why                                                                                     |
| ----------------------------------- | --------------------------------------------------------------------------------------- |
| `pmizio/typescript-tools.nvim`      | Drop-in replacement for `ts_ls` with project-wide diagnostics + faster large-repo perf. |
| `dmmulroy/ts-error-translator.nvim` | Translates cryptic TS errors into English.                                              |
| `marilari88/neotest-vitest`         | Vitest projects — swap in for `neotest-jest`.                                           |
| `b0o/SchemaStore.nvim`              | JSON schema for `tsconfig.json`, `package.json`, etc. via jsonls.                       |

## Gotchas

- **"Cannot find module"** after `npm i` → `:LspRestart`. ts_ls
  caches the dependency graph until restart.
- **`ts_ls` not attached** → check the file is `.ts` / `.tsx` (not
  `.js`); confirm with `:set filetype?`.
- **Format-on-save hangs** → ESLint on a huge file. Either narrow
  ESLint rules or remove it from `formatters_by_ft`.
- **Prettier finds nothing to format** → conform expects a project
  prettier (in `node_modules`) or a global install. Mason's prettier
  is the fallback.
