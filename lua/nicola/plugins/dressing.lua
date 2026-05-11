-- Dressing: drop-in replacement for vim.ui.select / vim.ui.input,
-- routing them through telescope for a uniform, prettier UX
-- (LSP rename prompts, code-action menus, etc.).

return {
    "stevearc/dressing.nvim",
    event = "VeryLazy",
    opts = {},
}
