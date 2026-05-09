-- ~/.config/nvim/init.lua
-- Tracked in git so this config can be cloned onto other machines.
-- Runtime/cache state lives outside this repo:
--   data:  ~/.local/share/nvim
--   state: ~/.local/state/nvim
--   cache: ~/.cache/nvim

-- Leader keys must be set before any plugin is loaded so plugin keymaps
-- pick up the correct leader. Keep these at the very top.
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

require("nicola.settings")
require("nicola.lazy")
