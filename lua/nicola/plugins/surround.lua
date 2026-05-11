-- nvim-surround: add/change/delete surrounding pairs.
-- Mnemonics:
--   ys{motion}{char}  - add surround        (e.g. ysiw" wraps word in quotes)
--   ds{char}          - delete surround
--   cs{old}{new}      - change surround
--   S{char} (visual)  - surround selection

return {
    "kylechui/nvim-surround",
    version = "*",
    event = "VeryLazy",
    config = function() require("nvim-surround").setup() end,
}
