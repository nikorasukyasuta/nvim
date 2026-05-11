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
require("nicola.keymaps")
require("nicola.tools")

-- Regenerate helptags for this config's own doc/ on startup so
-- `:help nicola` / `:help nicola-keymaps` etc. always resolve.
vim.api.nvim_create_autocmd("VimEnter", {
    once = true,
    callback = function()
        local doc = vim.fn.stdpath("config") .. "/doc"
        if vim.fn.isdirectory(doc) == 1 then
            pcall(vim.cmd, "silent! helptags " .. vim.fn.fnameescape(doc))
        end
    end,
})
