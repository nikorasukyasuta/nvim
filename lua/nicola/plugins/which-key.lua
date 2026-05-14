-- which-key: floating popup that lists available keymaps after you
-- press a prefix (e.g. <leader>). The `spec` table at the bottom
-- labels each <leader>X namespace so the popup is readable.

return {
    "folke/which-key.nvim",
    event = "VeryLazy",
    init = function()
        -- which-key relies on `timeoutlen` to know when to fire. Lower
        -- = popup appears faster, less time to type chord 2nd char.
        vim.o.timeout    = true
        vim.o.timeoutlen = 300
    end,
    opts = {
        -- "modern" / "classic" / "helix" — visual style of the popup.
        preset           = "modern",
        -- ms before the popup opens after the prefix is pressed.
        delay            = 200,
        -- Show a popup for any pending operator (e.g. after `d`, `y`).
        notify           = true,
        -- Show keymaps that lack a description (`desc = ...`).
        plugins = {
            marks       = true,    -- ' and ` registers
            registers   = true,    -- " and @
            spelling    = { enabled = true, suggestions = 20 },
            -- Show / hide built-in mapping groups in the popup.
            presets     = {
                operators    = true,    -- d, y, c, ...
                motions      = true,    -- w, b, e, ...
                text_objects = true,    -- iw, aw, i", ...
                windows      = true,    -- <C-w>...
                nav          = true,    -- <C-d>, gg, etc.
                z            = true,    -- folds, scroll
                g            = true,    -- g... commands
            },
        },
        win = {
            no_overlap = true,
            border     = "rounded",
            padding    = { 1, 2 },         -- { top/bottom, left/right }
            title      = true,
            title_pos  = "center",
            zindex     = 1000,
        },
        layout = {
            width   = { min = 20 },
            spacing = 3,
        },
        -- Visual style of the popup elements.
        icons = {
            breadcrumb = "»",
            separator  = "➜",
            group      = "+",
            ellipsis   = "…",
            mappings   = true,            -- show icons next to mapping kind
            colors     = true,
            keys       = {
                Up    = " ", Down = " ", Left = " ", Right = " ",
                C     = "󰘴 ", M    = "󰘵 ", D    = "󰘳 ", S    = "󰘶 ",
                CR    = "󰌑 ", Esc  = "󱊷 ", ScrollWheelDown = "󱕐 ",
                ScrollWheelUp = "󱕑 ", NL = "󰌑 ", BS = "󰁮", Space = "󱁐 ",
                Tab   = "󰌒 ", F1 = "󱊫", F2 = "󱊬", F3 = "󱊭", F4 = "󱊮",
            },
        },
        -- Show which keys are NOT yet mapped (`:WhichKey ` lists them).
        show_help        = true,
        show_keys        = true,
        -- Disable which-key for these buftypes / filetypes.
        disable = {
            buftypes  = {},
            filetypes = { "TelescopePrompt" },
        },
        -- Trigger the popup automatically (false = call :WhichKey to invoke).
        triggers = {
            { "<auto>", mode = "nixsotc" },
            { "s",      mode = { "n", "v" } },
        },
        -- Group/keymap labels. <leader>X gets a header in the popup.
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
