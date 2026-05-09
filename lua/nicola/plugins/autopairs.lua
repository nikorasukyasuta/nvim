-- Autopairs plugin, on demand when entering insert mode, to speed up typing of paired characters like parentheses, brackets, quotes, etc.

return {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    config = function()
        require("nvim-autopairs").setup({
            disable_filetype = { "TelescopePrompt", "vim" },
        })
    end,
}
