-- ToggleTerm: terminal windows you can summon and dismiss with one key,
-- plus dedicated terminals for lazygit / node / python.

return {
    "akinsho/toggleterm.nvim",
    version = "*",
    cmd = { "ToggleTerm", "TermExec" },
    -- `<leader>t...` is reserved for tests (neotest); terminal lives on
    -- `<C-\>` (the toggleterm default) plus `<leader>\\...` chords for
    -- the directional variants. Keeps test/terminal namespaces clean.
    keys = {
        { "<C-\\>",         "<cmd>ToggleTerm direction=float<CR>",            desc = "Terminal: floating" },
        { "<leader>\\h",    "<cmd>ToggleTerm direction=horizontal<CR>",       desc = "Terminal: horizontal" },
        { "<leader>\\v",    "<cmd>ToggleTerm direction=vertical size=80<CR>", desc = "Terminal: vertical" },
        { "<leader>\\f",    "<cmd>ToggleTerm direction=float<CR>",            desc = "Terminal: float" },
    },
    config = function()
        require("toggleterm").setup({
            size = function(term)
                if term.direction == "horizontal" then return 15
                elseif term.direction == "vertical"   then return vim.o.columns * 0.4
                end
            end,
            open_mapping      = [[<c-\>]],
            shade_terminals   = true,
            shading_factor    = 2,
            start_in_insert   = true,
            persist_size      = true,
            persist_mode      = true,
            direction         = "float",
            close_on_exit     = true,
            shell             = vim.o.shell,
            float_opts        = { border = "curved", winblend = 0 },
            highlights        = {
                FloatBorder = { link = "FloatBorder" },
                NormalFloat = { link = "NormalFloat" },
            },
        })

        -- Custom dedicated terminals
        local Terminal = require("toggleterm.terminal").Terminal

        local lazygit = Terminal:new({
            cmd = "lazygit",
            direction = "float",
            float_opts = { border = "curved" },
            hidden = true,
        })
        vim.keymap.set("n", "<leader>gG", function() lazygit:toggle() end,
            { desc = "LazyGit (toggleterm)", silent = true })

        local node = Terminal:new({ cmd = "node", hidden = true, direction = "float" })
        vim.keymap.set("n", "<leader>\\n", function() node:toggle() end,
            { desc = "Terminal: node REPL", silent = true })

        local python = Terminal:new({ cmd = "python3", hidden = true, direction = "float" })
        vim.keymap.set("n", "<leader>\\p", function() python:toggle() end,
            { desc = "Terminal: python REPL", silent = true })
    end,
}
