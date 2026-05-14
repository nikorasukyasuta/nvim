-- todo-comments: highlight TODO / FIXME / NOTE / HACK / WARN / PERF
-- comments and provide pickers (`:TodoTelescope`, `:TodoTrouble`,
-- `:TodoQuickFix`) to navigate them.

return {
    "folke/todo-comments.nvim",
    event = { "BufReadPost", "BufNewFile" },
    dependencies = { "nvim-lua/plenary.nvim" },
    cmd = { "TodoTrouble", "TodoTelescope", "TodoQuickFix", "TodoLocList" },
    keys = {
        { "]t", function() require("todo-comments").jump_next() end, desc = "Next TODO" },
        { "[t", function() require("todo-comments").jump_prev() end, desc = "Prev TODO" },
    },
    opts = {
        -- Show signs in the gutter for matching keywords.
        signs            = true,
        sign_priority    = 8,
        -- Keyword definitions. The key is the trigger as it appears in
        -- source comments (case-insensitive by default), and `alt` lists
        -- aliases that share the same icon/color.
        keywords = {
            FIX  = { icon = " ", color = "error", alt = { "FIXME", "BUG", "FIXIT", "ISSUE" } },
            TODO = { icon = " ", color = "info" },
            HACK = { icon = " ", color = "warning" },
            WARN = { icon = " ", color = "warning", alt = { "WARNING", "XXX" } },
            PERF = { icon = " ", alt = { "OPTIM", "PERFORMANCE", "OPTIMIZE" } },
            NOTE = { icon = " ", color = "hint", alt = { "INFO" } },
            TEST = { icon = "⏲ ", color = "test", alt = { "TESTING", "PASSED", "FAILED" } },
        },
        -- "default" matches xxx-style comments. "minimal" drops the icon.
        gui_style = {
            fg = "NONE",
            bg = "BOLD",
        },
        -- If true, the keyword's `alt` list is folded into one keyword
        -- group (otherwise alt entries get their own highlight).
        merge_keywords = true,
        highlight = {
            multiline           = true,         -- match across multi-line comments
            multiline_pattern   = "^.",         -- second-line pattern that continues a TODO
            multiline_context   = 10,           -- max lines to scan for multiline match
            -- Match on the keyword followed by either `:` or `(scope):`.
            before              = "",           -- highlight before the keyword
            keyword             = "wide",       -- "fg" | "bg" | "wide" | "wide_bg" | "wide_fg" | "fg"
            after               = "fg",         -- highlight after the keyword
            pattern             = [[.*<(KEYWORDS)\s*:]],
            comments_only       = true,         -- only match inside comments
            max_line_len        = 400,
            exclude             = {},
        },
        -- Diagnostic colors mapped to nvim's built-in highlight groups.
        colors = {
            error   = { "DiagnosticError",   "ErrorMsg",          "#DC2626" },
            warning = { "DiagnosticWarn",    "WarningMsg",        "#FBBF24" },
            info    = { "DiagnosticInfo",                         "#2563EB" },
            hint    = { "DiagnosticHint",                         "#10B981" },
            default = { "Identifier",                             "#7C3AED" },
            test    = { "Identifier",                             "#FF00FF" },
        },
        -- Search/grep settings used by `:TodoTelescope` etc.
        search = {
            command = "rg",
            args    = {
                "--color=never",
                "--no-heading",
                "--with-filename",
                "--line-number",
                "--column",
            },
            -- Regex matched (PCRE-ish via ripgrep). Default catches
            -- "// TODO:" / "# TODO" / "TODO(name):" etc.
            pattern = [[\b(KEYWORDS):]],
        },
    },
}
