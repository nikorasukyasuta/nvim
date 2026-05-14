-- conform.nvim: format-on-save dispatcher.
--
-- This is the SINGLE source of truth for formatting. lspconfig.lua
-- intentionally does NOT register a BufWritePre formatter; conform's
-- `lsp_fallback = true` covers the LSP case. Don't add a second
-- format-on-save anywhere or you'll get double-format / cursor jumps.

return {
    "stevearc/conform.nvim",
    event = { "BufReadPre", "BufNewFile" },
    cmd  = { "ConformInfo" },
    config = function()
        local conform = require("conform")

        conform.setup({
            -- Per-filetype formatter pipeline. Each value can be:
            --   { "a", "b" }                       run a, then b
            --   { "a", "b", stop_after_first = true }  pick first available
            --   { "a", "b", run_all = true }       run every available
            formatters_by_ft = {
                javascript      = { "prettier" },
                typescript      = { "prettier" },
                javascriptreact = { "prettier" },
                typescriptreact = { "prettier" },
                css             = { "prettier" },
                scss            = { "prettier" },
                html            = { "prettier" },
                json            = { "prettier" },
                jsonc           = { "prettier" },
                yaml            = { "prettier" },
                markdown        = { "prettier" },
                lua             = { "stylua" },
                python          = { "isort", "black" },
                -- Add new languages here. See docs/languages/<lang>.md
                -- for the canonical "what to drop in" recipes.
            },

            -- Format-on-save behavior. Set to `false` to disable globally
            -- (then call `:Format` or <leader>f manually).
            format_on_save = {
                lsp_fallback = true,    -- if no formatter is registered, use the LSP
                async        = false,   -- block save (sync) — preserves cursor / undo
                timeout_ms   = 1000,    -- abort if a formatter takes longer
                quiet        = false,   -- suppress "no formatter" notifications
            },

            -- Format-on-demand fallback (used by `:Format`, etc.)
            format_after_save = nil,

            -- Per-formatter overrides: prepend args, set cwd, swap binary.
            -- Examples (commented):
            -- formatters = {
            --     stylua  = { prepend_args = { "--column-width", "100" } },
            --     prettier = { args = { "--single-quote", "--print-width", "100" } },
            -- },
            formatters = {},

            -- "always" | "fallback" | "never" — when to run the LSP
            -- formatter alongside / instead of registered formatters.
            -- "fallback" matches the per-save behavior above.
            default_format_opts = {
                lsp_format = "fallback",
            },

            -- Log level for `:ConformInfo`.
            log_level = vim.log.levels.ERROR,

            -- Show notify popup on format errors.
            notify_on_error = true,
        })

        -- Manual format keymap. Visual mode formats only the selection.
        vim.keymap.set({ "n", "v" }, "<leader>f", function()
            conform.format({
                lsp_fallback = true,
                async        = false,
                timeout_ms   = 1000,
            })
        end, { desc = "Format file or range (in visual mode)" })

        -- Toggle format-on-save at runtime.
        vim.api.nvim_create_user_command("FormatToggle", function()
            local current = conform.format_on_save
            conform.format_on_save = current and nil or {
                lsp_fallback = true, async = false, timeout_ms = 1000,
            }
            vim.notify("Format on save: " .. (conform.format_on_save and "ON" or "OFF"))
        end, { desc = "Toggle format on save" })
    end,
}
