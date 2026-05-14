-- Trouble: pretty panel for diagnostics / quickfix / loclist / LSP
-- references / symbols / TODOs. The keymaps under <leader>x* in
-- lua/nicola/keymaps.lua open the different modes.

return {
    "folke/trouble.nvim",
    cmd = "Trouble",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
        -- Whether the trouble window should take focus when it opens.
        focus            = false,
        -- Suppress the "no results" notification.
        warn_no_results  = false,
        -- Open even when there are no results (so you don't get a
        -- silent no-op when triggering trouble).
        open_no_results  = true,
        -- Auto-close when the result list becomes empty.
        auto_close       = false,
        -- Auto-open when filling automatically (e.g. loclist watcher).
        auto_open        = false,
        -- Auto-refresh on buffer changes.
        auto_refresh     = true,
        -- Auto-jump to the only result when there's a single match.
        auto_jump        = false,
        -- Preview the result in its source buffer as you move.
        auto_preview     = true,
        -- Where the trouble window lives:
        --   "left" / "right" / "top" / "bottom" / "float"
        modes = {
            -- Each entry is a *mode* that maps to a source. The keys are
            -- arbitrary names you use with `:Trouble <name>`.
            diagnostics = { mode = "diagnostics", auto_open = false },
            symbols     = { mode = "symbols",   win = { position = "right" } },
            lsp         = { mode = "lsp",       win = { position = "right" } },
            qflist      = { mode = "qflist" },
            loclist     = { mode = "loclist" },
        },
        win = {
            -- Default window settings for non-floating modes.
            type        = "split",
            position    = "bottom",
            size        = { height = 10, width = 50 },
            border      = "none",
            title       = " Trouble ",
            title_pos   = "left",
            wo          = { winbar = "" },
        },
        preview = {
            -- Show source buffer in a floating preview alongside the list.
            type        = "main",         -- "main" reuses current window
            scratch     = true,
        },
        -- Folder + sign characters.
        icons = {
            indent  = {
                top         = "│ ",
                middle      = "├╴",
                last        = "└╴",
                fold_open   = " ",
                fold_closed = " ",
                ws          = "  ",
            },
            folder_closed = " ",
            folder_open   = " ",
            kinds = {
                Array         = " ",
                Boolean       = "󰨙 ",
                Class         = " ",
                Constant      = "󰏿 ",
                Constructor   = " ",
                Enum          = " ",
                EnumMember    = " ",
                Event         = " ",
                Field         = " ",
                File          = " ",
                Function      = "󰊕 ",
                Interface     = " ",
                Key           = " ",
                Method        = "󰊕 ",
                Module        = " ",
                Namespace     = "󰦮 ",
                Null          = " ",
                Number        = "󰎠 ",
                Object        = " ",
                Operator      = " ",
                Package       = " ",
                Property      = " ",
                String        = " ",
                Struct        = "󰆼 ",
                TypeParameter = " ",
                Variable      = "󰀫 ",
            },
        },
        -- Buffer-local keymaps inside the trouble window. Set any value
        -- to false to disable. The full action list lives at
        -- :help trouble-actions.
        keys = {
            ["?"]      = "help",
            r          = "refresh",
            R          = "toggle_refresh",
            q          = "close",
            o          = "jump_close",
            ["<esc>"]  = "cancel",
            ["<cr>"]   = "jump",
            ["<2-leftmouse>"] = "jump",
            ["<c-s>"]  = "jump_split",
            ["<c-v>"]  = "jump_vsplit",
            -- Tree manipulation
            ["}"]      = "next",
            ["]]"]     = "next",
            ["{"]      = "prev",
            ["[["]     = "prev",
            i          = "inspect",
            p          = "preview",
            P          = "toggle_preview",
            zo         = "fold_open",
            zO         = "fold_open_recursive",
            zc         = "fold_close",
            zC         = "fold_close_recursive",
            za         = "fold_toggle",
            zA         = "fold_toggle_recursive",
            zm         = "fold_more",
            zM         = "fold_close_all",
            zr         = "fold_reduce",
            zR         = "fold_open_all",
            zx         = "fold_update",
            zX         = "fold_update_all",
            zn         = "fold_disable",
            zN         = "fold_enable",
            zi         = "fold_toggle_enable",
            dd         = "delete",
        },
    },
}
