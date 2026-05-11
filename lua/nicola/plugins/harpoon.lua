-- Harpoon v2: bookmark a small set of files you care about right now
-- and jump between them instantly with <leader>1..4. Cures the
-- "20 buffers open and I lost the right one" disease.
-- Keymaps live in lua/nicola/keymaps.lua (<leader>ha, <leader>hh, <leader>1..4).

return {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function() require("harpoon"):setup() end,
}
