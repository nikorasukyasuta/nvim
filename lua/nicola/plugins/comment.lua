-- Comment.nvim: `gcc` to toggle current line, `gc` in visual mode for
-- a block. Plays nicely with treesitter context-aware comment strings.

return {
    "numToStr/Comment.nvim",
    event = { "BufReadPost", "BufNewFile" },
    dependencies = { "JoosepAlviste/nvim-ts-context-commentstring" },
    config = function()
        require("ts_context_commentstring").setup({ enable_autocmd = false })
        require("Comment").setup({
            pre_hook = require("ts_context_commentstring.integrations.comment_nvim").create_pre_hook(),
        })
    end,
}
