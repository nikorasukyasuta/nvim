-- Mason plugin configuration for Neovim, which manages external tools like LSP servers, linters, and formatters.

return {
    "williamboman/mason.nvim",
    dependencies = {
        "williamboman/mason-lspconfig.nvim",
        "WhoIsSethDaniel/mason-tool-installer.nvim",
    },
    config = function()
        require("mason").setup()

        require("mason-lspconfig").setup({
            automatic_installation = true,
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
            ensure_installed = {
                "prettier",
                "stylua", -- lua formatter
                "isort",  -- python formatter
                "black",  -- python formatter
                "pylint",
                "eslint_d",
            },
        })
    end,
}
