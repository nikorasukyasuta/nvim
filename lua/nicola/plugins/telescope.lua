-- Telescope: fuzzy finder. Defaults here cover the prompt layout,
-- per-picker behavior, and in-picker keymaps. The <leader>f* shortcuts
-- are at the bottom of this file (telescope sets them itself rather
-- than going through keymaps.lua because they depend on the module).

return {
    "nvim-telescope/telescope.nvim",
    tag = "0.1.6",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
        local actions = require("telescope.actions")

        require("telescope").setup({
            ----------------------------------------------------------------
            -- Global defaults applied to every picker
            ----------------------------------------------------------------
            defaults = {
                -- Prefix shown to the left of the prompt.
                prompt_prefix    = "   ",
                -- Marker shown next to the selected entry.
                selection_caret  = "  ",
                -- Marker for multi-selected entries.
                entry_prefix     = "  ",
                -- Where in the list a new selection lands.
                initial_mode     = "insert",
                -- "ascending" (top = top) or "descending" (top = bottom).
                selection_strategy = "reset",
                sorting_strategy = "ascending",      -- ↓ → top
                -- Layout & sizing.
                layout_strategy  = "horizontal",
                layout_config    = {
                    horizontal = {
                        prompt_position = "top",
                        preview_width   = 0.55,
                        results_width   = 0.8,
                    },
                    vertical   = { mirror = false },
                    width      = 0.87,
                    height     = 0.80,
                    preview_cutoff = 120,
                },
                -- File ignore patterns (applied to find/grep pickers).
                file_ignore_patterns = {
                    "%.git/",
                    "node_modules/",
                    "%.cache/",
                    "%.venv/",
                    "__pycache__/",
                    "target/",
                    "dist/",
                    "build/",
                    "%.lock",
                },
                -- Path display: "smart" / "tail" / "absolute" / {"truncate", n} / {"shorten", n}.
                path_display     = { "truncate" },
                winblend         = 0,
                border           = true,
                borderchars      = { "─", "│", "─", "│", "╭", "╮", "╯", "╰" },
                color_devicons   = true,
                use_less         = true,
                set_env          = { ["COLORTERM"] = "truecolor" },
                file_previewer   = require("telescope.previewers").vim_buffer_cat.new,
                grep_previewer   = require("telescope.previewers").vim_buffer_vimgrep.new,
                qflist_previewer = require("telescope.previewers").vim_buffer_qflist.new,
                buffer_previewer_maker = require("telescope.previewers").buffer_previewer_maker,
                -- In-prompt mappings. Telescope already ships sensible
                -- defaults; this overrides them. Add more freely.
                mappings = {
                    i = {
                        ["<C-n>"]  = actions.move_selection_next,
                        ["<C-p>"]  = actions.move_selection_previous,
                        ["<C-c>"]  = actions.close,
                        ["<CR>"]   = actions.select_default,
                        ["<C-x>"]  = actions.select_horizontal,
                        ["<C-v>"]  = actions.select_vertical,
                        ["<C-t>"]  = actions.select_tab,
                        ["<C-u>"]  = actions.preview_scrolling_up,
                        ["<C-d>"]  = actions.preview_scrolling_down,
                        ["<C-q>"]  = actions.send_to_qflist + actions.open_qflist,
                        ["<Tab>"]  = actions.toggle_selection + actions.move_selection_worse,
                        ["<S-Tab>"] = actions.toggle_selection + actions.move_selection_better,
                        ["<C-/>"]  = actions.which_key,
                    },
                    n = {
                        ["<Esc>"]  = actions.close,
                        ["q"]      = actions.close,
                        ["<CR>"]   = actions.select_default,
                        ["j"]      = actions.move_selection_next,
                        ["k"]      = actions.move_selection_previous,
                        ["?"]      = actions.which_key,
                    },
                },
            },

            ----------------------------------------------------------------
            -- Per-picker overrides. Anything not set falls back to
            -- `defaults` above.
            ----------------------------------------------------------------
            pickers = {
                find_files = {
                    hidden    = true,            -- show dotfiles
                    follow    = true,            -- follow symlinks
                    no_ignore = false,           -- still respect .gitignore
                },
                live_grep = {
                    additional_args = function() return { "--hidden" } end,
                },
                buffers = {
                    sort_lastused = true,
                    ignore_current_buffer = true,
                    mappings = { i = { ["<C-x>"] = actions.delete_buffer } },
                },
                git_commits = { },
                git_status  = { },
            },

            ----------------------------------------------------------------
            -- Extension configuration. Extensions you don't load can be
            -- listed here without effect — useful as a TODO list.
            ----------------------------------------------------------------
            extensions = {},
        })

        -- ── Keymaps ──────────────────────────────────────────────────
        local keymap = vim.keymap
        keymap.set("n", "<leader>ff", "<cmd>Telescope find_files<cr>",  { desc = "Find files in cwd" })
        keymap.set("n", "<leader>fg", "<cmd>Telescope live_grep<cr>",   { desc = "Live grep" })
        keymap.set("n", "<leader>fb", "<cmd>Telescope buffers<cr>",     { desc = "Open buffers" })
        keymap.set("n", "<leader>fs", "<cmd>Telescope git_status<cr>",  { desc = "Git status" })
        keymap.set("n", "<leader>fc", "<cmd>Telescope git_commits<cr>", { desc = "Git commits" })
    end,
}
