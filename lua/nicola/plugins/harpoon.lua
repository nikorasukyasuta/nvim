-- Harpoon v2: a tiny pinned-file list per project. <leader>1..4 jumps
-- straight to slot 1..4 without telescope friction. Treat it as
-- "bookmarks for the next 30 minutes" rather than long-term storage.
-- Keymaps in lua/nicola/keymaps.lua under <leader>h*.

return {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
        require("harpoon"):setup({
            -- Settings that apply to ALL harpoon lists. There is one
            -- "list" per `key()` value below — by default that's the cwd,
            -- so each project gets its own pinned set.
            settings = {
                -- Persist the list when the UI quick-menu closes.
                save_on_toggle    = false,
                -- Sync list state to disk when the UI closes.
                sync_on_ui_close  = false,
                -- Identifier for "which list am I on". The default uses
                -- libuv's cwd so each project root has its own slots.
                key = function() return vim.uv and vim.uv.cwd() or vim.loop.cwd() end,
                -- Track per-branch lists when inside a git repo.
                mark_branch       = false,
                -- Save state every time the list mutates (vs. on quit).
                save_on_change    = true,
                -- Auto-execute terminal sendcmd actions on press.
                enter_on_sendcmd  = false,
                -- Filetypes harpoon should refuse to add.
                excluded_filetypes = { "harpoon" },
                -- Render the harpoon list in the tabline.
                tabline           = false,
                tabline_prefix    = "   ",
                tabline_suffix    = "   ",
            },

            -- Per-list-type defaults. The "default" list is what
            -- :list():add() / :select(N) operates on. See
            -- `:help harpoon` for advanced list types (commands, marks).
            default = {
                -- Decide what gets stored when you call list:add(). The
                -- default stores file path + cursor position so :select(N)
                -- restores both.
                add = nil,                 -- function(possible_value) → list_item
                -- Customize what list:select(N) does.
                select = nil,              -- function(list_item, list, options)
                -- Display name in the quick-menu.
                display = nil,             -- function(list_item) → string
                -- Equality test (used to dedupe / find).
                equals  = nil,             -- function(a, b) → bool
                -- Validation: list_item must satisfy this to be accepted.
                BufLeave = nil,
                VimLeavePre = nil,
            },
        })
    end,
}
