-- LSP configuration. Mason installs the servers (see plugins/mason.lua);
-- this file configures them using the native vim.lsp.config API (Neovim 0.10+)
-- with server configs from nvim-lspconfig.
--
-- Buffer-local LSP keymaps are defined via the `LspAttach` autocmd in
-- lua/nicola/keymaps.lua so every server gets them automatically.
--
-- Format-on-save is owned by conform.nvim (plugins/formatter.lua) with
-- `lsp_fallback = true`, so we intentionally do NOT register a second
-- `BufWritePre` formatter here.

return {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
        "hrsh7th/cmp-nvim-lsp",
        { "folke/neodev.nvim", opts = {} },
    },
    config = function()
        require("neodev").setup({})

        local capabilities = require("cmp_nvim_lsp").default_capabilities()

        -- Pretty diagnostic signs.
        local signs = { Error = " ", Warn = " ", Hint = " ", Info = " " }
        for type, icon in pairs(signs) do
            local hl = "DiagnosticSign" .. type
            vim.fn.sign_define(hl, { text = icon, texthl = hl, numhl = hl })
        end
        vim.diagnostic.config({
            virtual_text = { spacing = 2, prefix = "●" },
            severity_sort = true,
            float = { border = "rounded", source = "if_many" },
            update_in_insert = false,
        })

        -- Servers we want configured. Keep this list in sync with
        -- `ensure_installed` in plugins/mason.lua.
        local servers = {
            "ts_ls", "cssls", "tailwindcss", "html",
            "jsonls", "eslint", "pyright", "lua_ls",
        }

        -- Per-server overrides/settings
        local server_opts = {
            lua_ls = {
                settings = {
                    Lua = {
                        diagnostics = { globals = { "vim" } },
                        workspace   = { checkThirdParty = false },
                        telemetry   = { enable = false },
                    },
                },
            },
            -- Add per-server overrides here, e.g.:
            -- pyright = { settings = { python = { analysis = { typeCheckingMode = "basic" } } } },
        }

        -- Configure each server using vim.lsp.config (native Neovim API)
        for _, name in ipairs(servers) do
            local config = require("lspconfig.configs." .. name)
            if config then
                -- Merge capabilities and user overrides into the default config
                local merged = vim.tbl_deep_extend("force",
                    config,
                    { capabilities = capabilities },
                    server_opts[name] or {}
                )
                -- Register with vim.lsp.config
                vim.lsp.config(name, merged)
            end
        end
        -- Enable all configured servers
        vim.lsp.enable(servers)
    end,
}
