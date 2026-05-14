# First-time Setup

Bootstrapping this config on a fresh machine.

## 1. Prerequisites

| Binary            | Why                                               | Install                                                                                            |
| ----------------- | ------------------------------------------------- | -------------------------------------------------------------------------------------------------- |
| `nvim` 0.10+      | The editor itself                                 | `pacman -S neovim` / `brew install neovim` / [appimage](https://github.com/neovim/neovim/releases) |
| `git`             | Plugin manager clones with this                   | distro package                                                                                     |
| `rg` (ripgrep)    | Telescope live grep                               | `pacman -S ripgrep` / `brew install ripgrep`                                                       |
| `fd`              | Faster telescope file finder                      | `pacman -S fd` / `brew install fd`                                                                 |
| A Nerd Font       | Icons in tree, statusline, etc.                   | <https://www.nerdfonts.com> — set your terminal font to e.g. `JetBrainsMono Nerd Font`             |
| `node` + `npm`    | Most LSPs (`ts_ls`, `eslint`, `cssls`, …) need it | `nvm install --lts`                                                                                |
| `python3` + `pip` | `pyright`, `black`, `isort`                       | distro package                                                                                     |
| `gcc` / `make`    | Treesitter parsers, LuaSnip's `jsregexp`          | `pacman -S base-devel` / `xcode-select --install`                                                  |
| `lazygit`         | `<leader>gg`                                      | <https://github.com/jesseduffield/lazygit>                                                         |
| `ollama`          | Local AI inference                                | `curl -fsSL https://ollama.com/install.sh \| sh`                                                   |
| `win32yank.exe`   | **WSL only** — clipboard bridge                   | `scoop install win32yank` on the Windows side                                                      |

## 2. Clone the config

```sh
git clone <this-repo> ~/.config/nvim
```

This repo intentionally tracks only configuration. Runtime state lives in
`~/.local/share/nvim`, `~/.local/state/nvim`, `~/.cache/nvim` and is
auto-created on first run.

## 3. First launch

```sh
nvim
```

Expect noise the first time:

1. **lazy.nvim** bootstraps itself, then auto-installs every plugin.
2. **Treesitter** compiles parsers (cc/make required).
3. **Mason** does _not_ run until a buffer of a matching filetype opens.
4. **LuaSnip** builds `jsregexp` via `make`.

Wait for `:Lazy` to show all green. If something failed:

```vim
:Lazy log
```

## 4. Install LSPs / formatters

Open any file matching a known filetype (a `.ts`, `.py`, `.lua`, …)
and Mason will start downloading the corresponding server because
`automatic_installation = true`. Watch progress with:

```vim
:Mason
```

To force-install everything up-front:

```vim
:MasonToolsInstall
```

## 5. Bring up Ollama (for the local AI)

```sh
# Background daemon
ollama serve &
# or, as a user service:
systemctl --user enable --now ollama

# Pull the two models referenced by lua/nicola/plugins/ai.lua
ollama pull qwen2.5-coder:1.5b-base
ollama pull qwen2.5-coder:7b-instruct
```

Verify:

```sh
ollama list
curl -s http://localhost:11434/api/tags | jq '.models[].name'
```

Open nvim, start typing in a code file, pause for ~250 ms → ghost-text
should appear. If not, see `troubleshooting.md → "AI never suggests"`.

## 6. Optional but nice

| Tool              | Why                                                                           |
| ----------------- | ----------------------------------------------------------------------------- |
| `gh` (GitHub CLI) | Pairs with lazygit's PR view                                                  |
| `delta`           | Better diff inside lazygit (set in `~/.config/lazygit/config.yml`)            |
| `tmux`            | Pairs with `<C-h/j/k/l>` if you also install vim-tmux-navigator               |
| `tree-sitter-cli` | Build parsers locally with `:TSInstall` for languages not in the default list |

## 7. Smoke test

A quick sequence that exercises most of the config:

```vim
:checkhealth
:Lazy
:Mason
:Telescope find_files
```

Then open a JS or Python file and check:

- LSP attached: `:LspInfo` shows a running server
- Completion: type a few chars, popup appears
- Format on save: write the buffer (`:w`) → conform.nvim runs
- AI ghost-text: pause typing → suggestion appears in dim text

If any of those fail, the relevant section in
[troubleshooting.md](troubleshooting.md) has the fix.
