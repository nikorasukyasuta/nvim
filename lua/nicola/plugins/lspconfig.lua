-- LSP configuration. Mason installs the servers (see plugins/mason.lua);
-- this file wires them into nvim-lspconfig with the cmp-nvim-lsp
-- completion capabilities.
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

        local lspconfig    = require("lspconfig")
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
        -- `ensure_installed` in plugins/mason.lua. Add per-server
        -- overrides to the `server_opts` table below.
        local servers = {
            "ts_ls", "cssls", "tailwindcss", "html",
            "jsonls", "eslint", "pyright", "lua_ls",
        }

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

        for _, name in ipairs(servers) do
            local opts = vim.tbl_deep_extend("force",
                { capabilities = capabilities },
                server_opts[name] or {}
            )
            if lspconfig[name] then
                lspconfig[name].setup(opts)
            end
        end
    end,
}
