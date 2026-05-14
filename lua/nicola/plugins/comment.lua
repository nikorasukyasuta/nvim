-- Comment.nvim: gcc / gc{motion} to toggle comments. Treesitter-aware
-- via nvim-ts-context-commentstring (matters in JSX, Vue, Svelte —
-- they need different comment styles inside vs outside the template).

return {
    "numToStr/Comment.nvim",
    event = { "BufReadPost", "BufNewFile" },
    dependencies = { "JoosepAlviste/nvim-ts-context-commentstring" },
    config = function()
        -- Register the TS-aware commentstring resolver. The autocmd path
        -- is disabled because Comment.nvim invokes it via the pre_hook
        -- below — autocmd would fire redundantly.
        require("ts_context_commentstring").setup({ enable_autocmd = false })

        require("Comment").setup({
            -- Add a space between the comment leader and the text.
            -- `padding = false` → "//foo" instead of "// foo".
            padding = true,
            -- Keep cursor where it was after the toggle (vs. moving to
            -- the next line).
            sticky  = true,
            -- Lines / patterns to skip when commenting a region. Either
            -- a string (lua pattern) or a function returning a pattern.
            -- Common use: ignore = "^$" to skip blank lines.
            ignore  = nil,
            -- Toggle mappings.
            toggler = {
                line  = "gcc",   -- toggle current line, line-style
                block = "gbc",   -- toggle current line, block-style
            },
            -- Operator-pending mappings (take a motion).
            opleader = {
                line  = "gc",    -- e.g. gcap (paragraph), gcG (to EOF)
                block = "gb",
            },
            -- Extra "add a comment" mappings.
            extra = {
                above = "gcO",   -- add comment line above
                below = "gco",   -- add comment line below
                eol   = "gcA",   -- add comment at end of line, enter insert
            },
            -- Which mapping groups to install.
            mappings = {
                basic = true,    -- gcc, gbc, gc{motion}, gb{motion}
                extra = true,    -- gco, gcO, gcA
            },
            -- Hooks (rarely needed except for treesitter context).
            pre_hook  = require("ts_context_commentstring.integrations.comment_nvim").create_pre_hook(),
            post_hook = nil,
        })
    end,
}
