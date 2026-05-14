-- nvim-surround: add / change / delete the pair around a target.
--
-- Quick reference (v4 defaults):
--   ys{motion}{c}   surround motion with c   (ysiw" → "word")
--   yss{c}          surround line
--   ds{c}           delete surrounding c
--   cs{old}{new}    change surrounding c
--   cst{tag}        change surrounding HTML/JSX tag
--   S{c}  (visual)  surround selection
--
-- Treesitter-aware via the `t` (tag) target — works in HTML/JSX/Vue.
-- Keymaps are set automatically; customize via vim.g settings if needed.

return {
    "kylechui/nvim-surround",
    version = "^4.0.0",
    event = "VeryLazy",
    config = function()
        require("nvim-surround").setup({
            -- Cursor placement after a surround:
            --   "begin"  jump to start of the inserted opening pair
            --   "end"    jump to start of the inserted closing pair
            --   "none"   leave cursor where it was
            move_cursor = "begin",
            -- Brief flash of the changed pair after the operation.
            highlight = { duration = 0 }, -- ms; 0 disables
            -- Indent surrounded lines using the buffer's filetype indenter
            -- when the surround spans multiple lines.
            indent_lines = function(start_row, end_row)
                local b = vim.bo
                -- Same logic nvim-surround uses internally; replace with nil
                -- to disable auto-indenting.
                if b.indentexpr ~= "" or b.lisp or b.cindent or b.smartindent or b.autoindent then
                    vim.cmd(("silent normal! %dG=%dG"):format(start_row, end_row))
                end
            end,
            -- Extra surround pairs you want to define beyond the built-ins
            -- (which already cover (), [], {}, <>, "", '', ``, t, f, ...).
            -- Example to add a markdown bold pair on `b`:
            --   surrounds = {
            --       ["b"] = {
            --           add = function() return { { "**" }, { "**" } } end,
            --       },
            --   },
            surrounds = {},
            -- Aliases let one char stand for several. Defaults shown:
            aliases = {
                ["a"] = ">", -- a → angle brackets
                ["b"] = ")", -- b → "any bracket"
                ["B"] = "}",
                ["r"] = "]",
                ["q"] = { '"', "'", "`" },                     -- q matches any quote
                ["s"] = { ")", "]", "}", ">", '"', "'", "`" }, -- s = "anything"
            },
        })
    end,
}
