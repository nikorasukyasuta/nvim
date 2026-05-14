-- nvim-colorizer: highlights CSS color literals (#fff, rgb(...), named
-- colors) inline so the actual color renders in the gutter / background.
-- Lazy-loaded on file read so it doesn't slow startup.

return {
    "norcalli/nvim-colorizer.lua",
    event = { "BufReadPre", "BufNewFile" },
    config = function()
        -- setup(filetypes, default_options)
        --   filetypes      list of filetypes (or "*" for all) plus
        --                  per-filetype option overrides.
        --   default_options applies to every filetype unless overridden.
        require("colorizer").setup(
            -- "*" = all filetypes. To restrict, swap for an explicit
            -- list:  { "css", "scss", "html", "javascript", "lua" }
            { "*" },
            {
                RGB      = true,   -- #RGB hex codes
                RRGGBB   = true,   -- #RRGGBB hex codes
                names    = true,   -- "Blue", "Red", named colors
                RRGGBBAA = false,  -- #RRGGBBAA (with alpha)
                rgb_fn   = false,  -- CSS rgb() / rgba() functions
                hsl_fn   = false,  -- CSS hsl() / hsla() functions
                css      = false,  -- enable all of: names, RGB, RRGGBB, rgb_fn, hsl_fn
                css_fn   = false,  -- enable all *_fn variants
                -- How to render the color:
                --   "background"  paint the bg behind the color text
                --   "foreground"  paint the text itself in the color
                --   "virtualtext" inline ●
                mode     = "background",
            }
        )
    end,
}
