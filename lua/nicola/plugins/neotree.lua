-- Neotree file explorer. Toggle keymap is in lua/nicola/keymaps.lua
-- (<leader>e to toggle, <leader>o to focus).

return {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    cmd = "Neotree",
    dependencies = {
        "nvim-lua/plenary.nvim",
        "nvim-tree/nvim-web-devicons",
        "MunifTanjim/nui.nvim",
    },
    opts = {
        close_if_last_window = true,
        popup_border_style   = "rounded",
        enable_git_status    = true,
        enable_diagnostics   = true,
        filesystem = {
            follow_current_file = { enabled = true },
            use_libuv_file_watcher = true,
            filtered_items = {
                visible = false,
                hide_dotfiles = false,
                hide_gitignored = true,
                hide_by_name = { ".DS_Store", "thumbs.db" },
                never_show = { ".git" },
            },
        },
        window = {
            width = 32,
            mappings = {
                ["<space>"] = "none",
                ["l"]       = "open",
                ["h"]       = "close_node",
                ["P"]       = { "toggle_preview", config = { use_float = true } },
                ["Y"]       = "copy_to_clipboard",
            },
        },
        default_component_configs = {
            indent = { with_markers = true, with_expanders = true },
            git_status = {
                symbols = {
                    added     = "✚",
                    modified  = "",
                    deleted   = "✖",
                    renamed   = "󰁕",
                    untracked = "",
                    ignored   = "",
                    unstaged  = "󰄱",
                    staged    = "",
                    conflict  = "",
                },
            },
        },
    },
}
