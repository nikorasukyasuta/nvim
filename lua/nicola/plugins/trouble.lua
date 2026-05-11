-- Trouble: pretty diagnostics / quickfix / LSP references list.
-- Keymaps live in lua/nicola/keymaps.lua (<leader>x...).

return {
    "folke/trouble.nvim",
    cmd = "Trouble",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
        focus = false,
        warn_no_results = false,
        open_no_results = true,
    },
}
