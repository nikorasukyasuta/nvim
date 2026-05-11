-- Bufferline: tab-line showing open buffers. Pairs with the <S-l>/<S-h>
-- buffer navigation keymaps in lua/nicola/keymaps.lua.

return {
    "akinsho/bufferline.nvim",
    version = "*",
    event = "VeryLazy",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
        options = {
            mode = "buffers",
            diagnostics = "nvim_lsp",
            show_buffer_close_icons = false,
            show_close_icon = false,
            always_show_bufferline = true,
            offsets = {
                {
                    filetype = "neo-tree",
                    text = "Explorer",
                    text_align = "center",
                    separator = true,
                },
            },
        },
    },
}
