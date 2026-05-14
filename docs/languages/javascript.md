# JavaScript

## What's already wired

| Piece              | Provider                                        |
| ------------------ | ----------------------------------------------- |
| LSP                | `ts_ls` (handles `.js` / `.jsx` via JS allowJs) |
| Lint / autofix LSP | `eslint`                                        |
| Treesitter         | `javascript`                                    |
| Formatter          | `prettier` (via conform)                        |
| Lint formatter     | `eslint_d` (installed via mason-tool-installer) |
| Tests              | neotest + `neotest-jest`                        |
| Auto-close JSX     | `nvim-ts-autotag`                               |

JS files Just Work. Even without a `tsconfig.json`, `ts_ls` provides
basic completion via JSDoc inference.

## What you need to add

Nothing. Optional: a `jsconfig.json` for richer LSP behavior:

```json
{
  "compilerOptions": { "checkJs": true, "module": "esnext", "target": "es2022" }
}
```

`checkJs: true` makes the LSP type-check your JS using JSDoc
annotations — a low-friction way to get TS benefits without writing
TS.

## First file

```sh
mkdir /tmp/js-demo && cd /tmp/js-demo
npm init -y && npm i -D jest
nvim sum.js
```

```js
// sum.js
/** @param {number} a @param {number} b @returns {number} */
export const sum = (a, b) => a + b;
```

```js
// sum.test.js
import { sum } from "./sum.js";
test("adds", () => {
  expect(sum(2, 3)).toBe(5);
});
```

`<leader>tt` runs the test. Hover over `sum` with `K` — the inferred
signature shows up because of the JSDoc.

## Idiomatic workflow

Mostly identical to [TypeScript](typescript.md). The differences:

- **Imports** — `<leader>ca` → "Add missing imports" works the same.
- **Type hints come from JSDoc** — `/** @type {Foo} */` annotations
  are honored. Mouse over with `K`.
- **ESLint does the heavy lifting** — without a TS compiler, ESLint
  is your main correctness tool. `<leader>ca` exposes its `--fix`
  suggestions.

## Plain Node vs ESM vs bundler

| Setup              | `package.json`             |
| ------------------ | -------------------------- |
| CommonJS (default) | (nothing)                  |
| Native ESM         | `"type": "module"`         |
| Mixed              | `.cjs` / `.mjs` extensions |

`ts_ls` reads `package.json` to know which dialect a file is. If
imports look broken, check `"type"`.

## Recommended extras

| Plugin                                                | Why                                                                        |
| ----------------------------------------------------- | -------------------------------------------------------------------------- |
| `b0o/SchemaStore.nvim`                                | JSON Schema for `package.json`, `eslintrc`, `prettierrc`, etc. via jsonls. |
| `marilari88/neotest-vitest`                           | If your project uses vitest.                                               |
| `mfussenegger/nvim-dap` + `mxsdev/nvim-dap-vscode-js` | Step debugging Node / Chrome.                                              |

## Gotchas

- **"Property does not exist" warnings in plain JS** → either
  disable `checkJs` in `jsconfig.json` or add JSDoc types.
- **ESLint flat config (eslint.config.js)** — supported in modern
  `eslint-lsp`, but the server detects v8 vs v9 by inspecting
  `node_modules`. If your project upgraded ESLint and the LSP
  doesn't catch up: `:LspRestart`.
- **`<leader>tf` runs but finds no tests** — neotest-jest looks for
  the project's jest binary in `node_modules/.bin`. Confirm with
  `ls node_modules/.bin/jest`.
