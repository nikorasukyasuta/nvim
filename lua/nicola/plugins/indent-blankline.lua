-- Vertical indent guides with treesitter-aware scope highlight.

return {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
        indent = { char = "│", tab_char = "│" },
        scope  = { enabled = true, show_start = false, show_end = false },
        exclude = {
            filetypes = {
                "help", "alpha", "dashboard", "neo-tree", "Trouble", "lazy",
                "mason", "notify", "toggleterm", "lazyterm",
            },
        },
    },
}
