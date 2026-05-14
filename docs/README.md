# Nicola's Neovim Config — Documentation

Documentation for this configuration. Start with whatever matches what you
want to do right now.

## Reference

| File                                       | What's in it                                                                                      |
| ------------------------------------------ | ------------------------------------------------------------------------------------------------- |
| [overview.md](overview.md)                 | How the config is organized: directory layout, plugin manager, load order, design decisions.      |
| [keymaps.md](keymaps.md)                   | **The cheat sheet.** Every keybinding, grouped by purpose. Keep this open in a split.             |
| [plugins.md](plugins.md)                   | One-line description of every installed plugin and which file configures it.                      |
| [setup.md](setup.md)                       | First-time bootstrap: external binaries (Ollama, lazygit, ripgrep, …), `:Lazy sync`, Mason.       |
| [troubleshooting.md](troubleshooting.md)   | Symptoms → fixes for the things that commonly go wrong.                                           |
| [contributing.md](contributing.md)         | Conventions for adding plugins: file template, lazy-load triggers, keymap rules, docs checklist.  |
| [languages/README.md](languages/README.md) | Per-language quick-starts — status table + per-language guides for TS, JS, Lua, Go, Rust, C, Zig. |

## Workflows

Focused guides for the day-to-day things you'll actually do. Each is short
and answers "how do I do X?" rather than "what does plugin Y configure?".

| File                                                                   | When to read                                                                                |
| ---------------------------------------------------------------------- | ------------------------------------------------------------------------------------------- |
| [workflows/coding.md](workflows/coding.md)                             | Writing code: completion, LSP nav, format on save, snippets.                                |
| [workflows/navigation.md](workflows/navigation.md)                     | Moving fast: telescope, harpoon, buffers, file tree, jumplist.                              |
| [workflows/ai.md](workflows/ai.md)                                     | Using the local Ollama-backed AI for inline suggestions and chat.                           |
| [workflows/git.md](workflows/git.md)                                   | Hunks, blame, staging, lazygit, conflict resolution.                                        |
| [workflows/testing.md](workflows/testing.md)                           | Running tests with neotest, reading output, debugging failures.                             |
| [workflows/terminal.md](workflows/terminal.md)                         | Floating / split / dedicated REPL terminals via toggleterm.                                 |
| [workflows/refactoring.md](workflows/refactoring.md)                   | Rename, code actions, surround, comment, multi-file edits.                                  |
| [workflows/search-replace.md](workflows/search-replace.md)             | Project-wide search, grep, replace, todo-tracking.                                          |
| [workflows/debugging-the-editor.md](workflows/debugging-the-editor.md) | When _nvim_ (not your code) misbehaves — `:checkhealth`, `:verbose map`, bisecting plugins. |

## Reading order for a new user

1. [setup.md](setup.md) — get external dependencies in place
2. [overview.md](overview.md) — 5-minute mental model of the config
3. [keymaps.md](keymaps.md) — skim, don't memorize
4. [workflows/coding.md](workflows/coding.md) — start writing code
5. Pull other workflow guides on demand
