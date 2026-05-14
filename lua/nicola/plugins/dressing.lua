-- dressing.nvim: replaces vim.ui.input / vim.ui.select with prettier
-- backends. Affects LSP rename prompts, code-action menus, telescope-
-- adjacent select pickers, etc.

return {
    "stevearc/dressing.nvim",
    event = "VeryLazy",
    opts = {
        ----------------------------------------------------------------
        -- vim.ui.input → floating prompt (used by :IncRename, telescope,
        --                                  vim.lsp.buf.rename, ...)
        ----------------------------------------------------------------
        input = {
            enabled       = true,
            -- Default text shown in the prompt before any user input.
            default_prompt = "Input:",
            -- Keep the prompt as-is (don't lowercase / strip colon etc.).
            trim_prompt   = true,
            -- "left" | "center" | "right" — within the floating window.
            title_pos     = "left",
            insert_only   = true,    -- start in insert; quit on <Esc>
            start_in_insert = true,
            -- Anchor / sizing of the floating window.
            anchor        = "SW",
            border        = "rounded",
            relative      = "cursor",
            prefer_width  = 40,
            width         = nil,     -- nil → prefer_width is used
            max_width     = { 140, 0.9 },
            min_width     = { 20, 0.2 },
            buf_options   = {},
            win_options   = {
                wrap        = false,
                list        = true,
                listchars   = "precedes:…,extends:…",
                sidescrolloff = 0,
            },
            -- Map for the prompt buffer.
            mappings = {
                n = { ["<Esc>"] = "Close", ["<CR>"] = "Confirm" },
                i = {
                    ["<C-c>"]  = "Close",
                    ["<CR>"]   = "Confirm",
                    ["<Up>"]   = "HistoryPrev",
                    ["<Down>"] = "HistoryNext",
                },
            },
            -- Override per-prompt. Return a table merged on top of the
            -- defaults above. nil = no override.
            override = function(conf) return conf end,
            -- Use vim.ui.input even from cmdline. Disable for compat.
            get_config = nil,
        },

        ----------------------------------------------------------------
        -- vim.ui.select → menu (used by code-action picker, snippet
        --                       choices, vim.lsp.buf.code_action, ...)
        ----------------------------------------------------------------
        select = {
            enabled        = true,
            -- "telescope" | "fzf" | "fzf_lua" | "nui" | "builtin"
            backend        = { "telescope", "fzf_lua", "fzf", "builtin", "nui" },
            -- Trim the trailing colon from the prompt.
            trim_prompt    = true,
            -- Per-backend options.
            telescope      = nil,                    -- nil = telescope's defaults
            fzf            = { window = { width = 0.5, height = 0.4 } },
            fzf_lua        = { winopts = { height = 0.5, width = 0.5 } },
            nui = {
                position    = "50%",
                size        = nil,
                relative    = "editor",
                border      = { style = "rounded" },
                buf_options = { swapfile = false, filetype = "DressingSelect" },
                win_options = { winblend = 0 },
                max_width   = 80,
                max_height  = 40,
                min_width   = 40,
                min_height  = 10,
            },
            builtin = {
                show_numbers  = true,
                anchor        = "NW",
                border        = "rounded",
                relative      = "editor",
                buf_options   = {},
                win_options   = { cursorline = true, cursorlineopt = "both" },
                width         = nil,
                max_width     = { 140, 0.8 },
                min_width     = { 40, 0.2 },
                height        = nil,
                max_height    = 0.9,
                min_height    = { 10, 0.2 },
                mappings      = { ["<Esc>"] = "Close", ["<C-c>"] = "Close", ["<CR>"] = "Confirm" },
            },
            -- Format each item before showing it. Receives the original.
            format_item_override = {},
            get_config = nil,
        },
    },
}
