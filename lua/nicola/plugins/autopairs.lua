-- nvim-autopairs: closes brackets/quotes/tags as you type.
-- Loaded on InsertEnter to avoid touching startup time.

return {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    opts = {
        -- Filetypes where ALL pairing is disabled. Telescope's prompt
        -- buffer would otherwise eat your `(` keys.
        disable_filetype       = { "TelescopePrompt", "vim" },
        -- Pause pairing while you're recording / replaying a macro.
        disable_in_macro       = true,
        -- Pause pairing inside visual-block insert.
        disable_in_visualblock = false,
        -- Pause pairing in `:%s/.../.../` replace mode.
        disable_in_replace_mode = true,
        -- Don't add a closing pair if the next character matches this
        -- pattern. Default: "skip when next char is alnum / quote / etc."
        ignored_next_char       = [=[[%w%%%'%[%"%.%`%$]]=],
        -- Move the cursor right past a closing bracket if you type it
        -- when the bracket already exists.
        enable_moveright        = true,
        -- After typing `"`, also surround the next word/quote.
        enable_afterquote       = true,
        -- Don't add a `)` if the line already has unbalanced brackets.
        enable_check_bracket_line = true,
        -- Allow `(` inside a string to be auto-paired (e.g. inside "...").
        enable_bracket_in_quote = true,
        -- Match abbreviations (`:iabbr`) for auto-expansion.
        enable_abbr             = false,
        -- Each pair edit is its own undo block — `u` undoes one pair at
        -- a time instead of the whole insert.
        break_undo              = true,
        -- Use treesitter to decide whether to pair (smarter, costlier).
        check_ts                = false,
        ts_config               = {
            -- When check_ts = true, don't pair `"` inside these TS nodes.
            lua = { "string", "source" },
            javascript = { "string", "template_string" },
            java       = false,
        },
        -- Map <CR> to insert a newline between pair characters
        -- (e.g. `{|}` + <CR> → cursor on a new indented line).
        map_cr  = true,
        -- Map <BS> to delete both halves of a pair when adjacent.
        map_bs  = true,
        -- Same as <BS> but for <C-h>.
        map_c_h = false,
        -- Same idea for <C-w> (delete word).
        map_c_w = false,
        fast_wrap = {
            -- Press <M-e> after `(` to wrap the next word in `(...)`.
            map           = "<M-e>",
            chars         = { "{", "[", "(", '"', "'" },
            pattern       = [=[[%'%"%>%]%)%}%,]]=],
            end_key       = "$",
            before_key    = "h",
            after_key     = "l",
            cursor_pos_before = true,
            keys          = "qwertyuiopzxcvbnmasdfghjkl",
            manual_position = true,
            highlight     = "Search",
            highlight_grey = "Comment",
        },
    },
}
