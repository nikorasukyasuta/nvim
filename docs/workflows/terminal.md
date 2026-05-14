# Workflow: Terminal

`toggleterm.nvim` gives a single keystroke to summon a shell, plus
dedicated terminals for tools you reach for often (lazygit, node,
python).

## Summon

| Key          | Mode      | What you get                                      |
| ------------ | --------- | ------------------------------------------------- |
| `<C-\>`      | n / i / t | Toggle floating terminal (the default driver)     |
| `<leader>\f` | n         | Floating terminal (alias)                         |
| `<leader>\h` | n         | Horizontal split below                            |
| `<leader>\v` | n         | Vertical split on the right (~40% width)          |
| `<leader>\n` | n         | Dedicated `node` REPL                             |
| `<leader>\p` | n         | Dedicated `python3` REPL                          |
| `<leader>gG` | n         | `lazygit` in a float (separate from `<leader>gg`) |

`<C-\>` is the **same** keystroke regardless of how you opened the
terminal — toggle out without thinking.

## Inside a terminal buffer

A `:terminal` buffer is in "terminal-insert" mode by default —
keystrokes pass through to the shell. To do vim things (scroll,
copy, jump), step out:

| Key                     | Action                                                       |
| ----------------------- | ------------------------------------------------------------ |
| `<Esc>`                 | Leave terminal-insert mode (back to normal-mode-in-terminal) |
| `<C-h/j/k/l>`           | Move to adjacent window (terminal-mode)                      |
| `i` / `a`               | Re-enter terminal-insert                                     |
| `gg` / `G`              | Scroll to top / bottom of buffer                             |
| `y` after visual select | Copy output as usual                                         |

The terminal buffer **persists** while open even when toggled away —
your shell history and state are preserved.

## Dedicated REPL terminals

`<leader>\n` and `<leader>\p` open separate terminals that always
launch the given command. They survive toggling and stay scoped to
that REPL. Useful for:

- Trying a quick snippet (`<leader>\n`, paste expression, see result)
- Math / scripting on the side (`<leader>\p`)
- Keeping a `node` instance loaded with your project required, while
  using `<C-\>` for ad-hoc shell stuff

## Multiple terminals

Beyond the dedicated ones, you can have any number of generic
toggleterms:

```vim
:1ToggleTerm direction=horizontal
:2ToggleTerm direction=horizontal
:ToggleTermSendCurrentLine
:ToggleTermSendVisualSelection
```

The trailing-number `<C-\>` prefix isn't bound here — invoke by command
when you actually want it. Most workflows do fine with one float + the
dedicated REPLs.

## Running a command without leaving normal mode

```vim
:TermExec cmd="cargo build" direction=horizontal
```

Output streams into a split. Combined with `<leader>tx` to stop, it's
a quick "run-without-leaving-buffer" loop.

## Sending lines from a buffer to a REPL

This is the killer feature of dedicated REPLs. Put your cursor on a
line and:

```vim
:ToggleTermSendCurrentLine
```

Or select lines visually and:

```vim
:ToggleTermSendVisualSelection
```

Bind these in `keymaps.lua` if you do it constantly:

```lua
map("n", "<leader>cl", "<cmd>ToggleTermSendCurrentLine<CR>",
    opts("Send line to terminal"))
map("v", "<leader>cl", "<cmd>ToggleTermSendVisualSelection<CR>",
    opts("Send selection to terminal"))
```

## When to use this vs `:!`

| Want                                      | Use                                           |
| ----------------------------------------- | --------------------------------------------- |
| One quick shell command, throwaway output | `:!ls -la`                                    |
| Iterative shell session                   | `<C-\>`                                       |
| Long-running process (server, watcher)    | `<leader>\h` (horizontal split, kept visible) |
| Language REPL                             | `<leader>\n` / `<leader>\p`                   |
| Git stuff                                 | `<leader>gg` (lazygit, not a raw shell)       |
| Test output                               | `<leader>tO` (neotest panel — not a shell)    |

## Configuration knobs

In `lua/nicola/plugins/toggleterm.lua`:

```lua
size = function(term)
    if term.direction == "horizontal" then return 15
    elseif term.direction == "vertical"   then return vim.o.columns * 0.4
    end
end,
float_opts = { border = "curved", winblend = 0 },
shade_terminals = true,
shading_factor  = 2,
```

- `shade_terminals` darkens terminal backgrounds for a subtle "this
  is a different mode" cue. Disable if you find it distracting.
- `float_opts.winblend = 15` (instead of 0) makes the float
  semi-transparent.

## Common gotchas

- **Mouse scrolling moves the _file_ cursor**, not the terminal
  scrollback. `<Esc>` first, then scroll.
- **Slow startup of dedicated REPLs** the first time only — node/python
  loads happen on demand.
- **`<C-\>` doesn't work in some terminals** (rare). Open `:checkhealth`
  → look for "keys not mapped"; rebind in `toggleterm.lua`'s `keys`.
