-- Which-key: floating popup that lists keybindings after you press
-- <leader> (or any prefix). Massive QoL upgrade for memory.

return {
    "folke/which-key.nvim",
    event = "VeryLazy",
    init = function()
        vim.o.timeout = true
        vim.o.timeoutlen = 300
    end,
    opts = {
        preset = "modern",
        delay = 200,
        spec = {
            { "<leader>a",  group = "AI" },
            { "<leader>b",  group = "Buffer" },
            { "<leader>c",  group = "Code" },
            { "<leader>d",  group = "Diagnostics" },
            { "<leader>f",  group = "Find / Format" },
            { "<leader>g",  group = "Git" },
            { "<leader>h",  group = "Harpoon" },
            { "<leader>n",  group = "Nicola tools" },
            { "<leader>r",  group = "Rename" },
            { "<leader>s",  group = "Splits" },
            { "<leader>t",  group = "Tests" },
            { "<leader>\\", group = "Terminal" },
            { "<leader>x",  group = "Trouble" },
        },
    },
}
