-- Statusline for Neovim. Auto-themes against the active colorscheme.
-- Most users only ever change `sections` (what each segment shows)
-- and `theme`. The full default surface is laid out below; tweak in
-- place rather than guessing what's available.

return {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    event = "VeryLazy",
    opts = {
        options = {
            -- "auto" picks a theme matching your colorscheme. Override
            -- with explicit "kanagawa", "tokyonight", "gruvbox", etc.
            theme                = "auto",
            -- Icons require a Nerd Font.
            icons_enabled        = true,
            -- Outer separators between sections.
            component_separators = { left = "", right = "" },
            -- Inner separators between components within a section.
            section_separators   = { left = "", right = "" },
            -- Filetypes that should not get a statusline (the file tree
            -- has its own header, etc.).
            disabled_filetypes   = {
                statusline = { "neo-tree", "alpha", "dashboard" },
                winbar     = {},
            },
            -- false  → one statusline per window
            -- true   → one statusline at the very bottom of the screen
            globalstatus         = true,
            -- How often (ms) lualine recomputes. Lower = snappier, more CPU.
            refresh              = { statusline = 1000, tabline = 1000, winbar = 1000 },
            ignore_focus         = {},        -- filetypes that never become "active"
            always_divide_middle = true,
        },
        -- Each section is a list of components. Built-ins:
        --   "mode"        normal/insert/visual/...
        --   "branch"      git branch (needs gitsigns or fugitive)
        --   "diff"        +/-/~ since HEAD (gitsigns)
        --   "diagnostics" LSP error/warn/info/hint counts
        --   "filename"    with modified flag
        --   "filetype"    icon + name
        --   "encoding"    "utf-8"
        --   "fileformat"  unix/dos/mac
        --   "progress"    "Top"/"Bot"/"42%"
        --   "location"    "1:1"
        sections = {
            lualine_a = { "mode" },
            lualine_b = { "branch", "diff", "diagnostics" },
            lualine_c = { { "filename", path = 1 } },     -- 0 just name, 1 relative, 2 absolute, 3 +tilde
            lualine_x = { "encoding", "fileformat", "filetype" },
            lualine_y = { "progress" },
            lualine_z = { "location" },
        },
        -- Same shape as `sections` but for the "inactive" window.
        inactive_sections = {
            lualine_a = {},
            lualine_b = {},
            lualine_c = { "filename" },
            lualine_x = { "location" },
            lualine_y = {},
            lualine_z = {},
        },
        -- Top-of-screen tab line (off by default — bufferline.nvim owns this).
        tabline   = {},
        -- Per-window status bar above each window (off by default).
        winbar    = {},
        inactive_winbar = {},
        -- Plugin extensions: pre-built section configs for special buffers
        -- (e.g. quickfix, neo-tree, lazy, fugitive). Add by string name.
        extensions = { "neo-tree", "lazy", "trouble", "toggleterm", "quickfix" },
    },
}
