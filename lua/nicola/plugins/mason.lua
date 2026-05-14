-- Mason: install/manage external LSP servers, linters, formatters.
-- Mason itself only knows about *binaries*; nvim-lspconfig
-- (lspconfig.lua) wires them into nvim, conform.nvim (formatter.lua)
-- runs the formatters. Keep `ensure_installed` here in sync with the
-- `servers` list in lspconfig.lua and `formatters_by_ft` in
-- formatter.lua.

return {
    "williamboman/mason.nvim",
    dependencies = {
        "williamboman/mason-lspconfig.nvim",
        "WhoIsSethDaniel/mason-tool-installer.nvim",
    },
    build = ":MasonUpdate",
    config = function()
        require("mason").setup({
            -- Where Mason installs everything.
            install_root_dir = vim.fn.stdpath("data") .. "/mason",
            -- Append Mason's bin to PATH so other tools (and conform)
            -- can find the installed binaries. "prepend" gives Mason
            -- precedence over system installs; "skip" never touches PATH.
            PATH             = "prepend",
            -- Log level for `:MasonLog`.
            log_level        = vim.log.levels.INFO,
            -- Concurrent installs. Higher = faster initial setup, more
            -- network/CPU pressure.
            max_concurrent_installers = 4,
            -- Mirror used to fetch package metadata.
            registries       = { "github:mason-org/mason-registry" },
            -- HTTP/HTTPS proxy. nil = use environment.
            providers        = {
                "mason.providers.registry-api",
                "mason.providers.client",
            },
            github           = { download_url_template = "https://github.com/%s/releases/download/%s/%s" },
            pip              = {
                upgrade_pip          = false,
                install_args         = {},
            },
            ui = {
                check_outdated_packages_on_open = true,
                border    = "rounded",
                width     = 0.8,
                height    = 0.9,
                icons = {
                    package_installed   = "◍",
                    package_pending     = "◍",
                    package_uninstalled = "◍",
                },
                keymaps = {
                    toggle_package_expand   = "<CR>",
                    install_package         = "i",
                    update_package          = "u",
                    check_package_version   = "c",
                    update_all_packages     = "U",
                    check_outdated_packages = "C",
                    uninstall_package       = "X",
                    cancel_installation     = "<C-c>",
                    apply_language_filter   = "<C-f>",
                },
            },
        })

        require("mason-lspconfig").setup({
            -- Auto-install any server that gets configured by lspconfig
            -- but isn't yet installed.
            automatic_installation = true,
            -- Servers to install up-front (rather than wait for the
            -- first matching buffer to open). Keep in sync with
            -- `servers` in lspconfig.lua.
            ensure_installed = {
                "cssls",
                "eslint",
                "html",
                "jsonls",
                "ts_ls",       -- formerly "tsserver"
                "pyright",
                "tailwindcss",
                "lua_ls",      -- for editing this nvim config itself
            },
        })

        require("mason-tool-installer").setup({
            -- Non-LSP tools: formatters, linters, debug adapters.
            ensure_installed = {
                "prettier",
                "stylua",      -- lua formatter
                "isort",       -- python import sorter
                "black",       -- python formatter
                "pylint",
                "eslint_d",    -- daemon-mode eslint, faster than vanilla
            },
            -- "prompt" | "always" | "never" — when to install missing
            -- tools on startup. "prompt" asks once.
            auto_update         = false,
            run_on_start        = true,
            -- Delay (ms) after start before kicking off installs.
            start_delay         = 3000,
            -- Apply concurrent install limit from mason.nvim.
            debounce_hours      = nil,
            integrations        = {
                ["mason-lspconfig"]    = true,
                ["mason-null-ls"]      = false,
                ["mason-nvim-dap"]     = false,
            },
        })
    end,
}
