-- Neotest: language-agnostic test runner UI.
--
-- Adapters bundled here match the languages already in mason/lspconfig:
--   - JavaScript / TypeScript (jest)
--   - Python (pytest)
--   - Go
--   - Rust (cargo test)
-- Add more by extending the `adapters` list and adding the plugin dep.
--
-- Test keymaps (<leader>tt, <leader>tf, <leader>ts ...) live in
-- lua/nicola/keymaps.lua so they are discoverable in one place.

return {
    "nvim-neotest/neotest",
    cmd = { "Neotest" },
    keys = { "<leader>tt", "<leader>tf", "<leader>ts", "<leader>to", "<leader>tO" },
    dependencies = {
        "nvim-neotest/nvim-nio",
        "nvim-lua/plenary.nvim",
        "antoinemadec/FixCursorHold.nvim",
        "nvim-treesitter/nvim-treesitter",
        -- Adapters
        "nvim-neotest/neotest-jest",
        "nvim-neotest/neotest-python",
        "nvim-neotest/neotest-go",
        "rouge8/neotest-rust",
    },
    config = function()
        require("neotest").setup({
            adapters = {
                require("neotest-jest")({
                    jestCommand = "npx jest --no-coverage",
                    env = { CI = true },
                    cwd = function() return vim.fn.getcwd() end,
                }),
                require("neotest-python")({
                    dap = { justMyCode = false },
                    runner = "pytest",
                }),
                require("neotest-go"),
                require("neotest-rust"),
            },
            quickfix = { enabled = false, open = false },
            output   = { enabled = true, open_on_run = false },
            output_panel = { enabled = true, open = "botright split | resize 15" },
            status   = { virtual_text = true, signs = true },
            summary  = {
                enabled = true,
                animated = true,
                follow = true,
                expand_errors = true,
                mappings = {
                    expand        = { "<CR>", "<2-LeftMouse>" },
                    expand_all    = "e",
                    output        = "o",
                    short         = "O",
                    attach        = "a",
                    jumpto        = "i",
                    stop          = "u",
                    run           = "r",
                    debug         = "d",
                    mark          = "m",
                    run_marked    = "R",
                    debug_marked  = "D",
                    clear_marked  = "M",
                    target        = "t",
                    clear_target  = "T",
                    next_failed   = "J",
                    prev_failed   = "K",
                    watch         = "w",
                },
            },
            icons = {
                expanded   = "",
                child_prefix = "",
                child_indent = " ",
                final_child_prefix = "",
                non_collapsible = "",
                collapsed = "",
                passed   = "",
                running  = "",
                failed   = "",
                skipped  = "",
                unknown  = "",
                running_animated = { "/", "|", "\\", "-", "/", "|", "\\", "-" },
            },
            floating = { border = "rounded", max_height = 0.8, max_width = 0.8 },
        })
    end,
}
