-- nicola.tools — entry point for this config's custom plugins.
--
-- These four plugins are *internal* (no GitHub URL, no install step),
-- so they don't have a lazy.nvim spec. They are loaded directly by
-- `require("nicola.tools")` from init.lua and each one registers its
-- own :Nicola* user commands.
--
-- Modules:
--   cheats     - floating-window keymap cheatsheet         :NicolaCheats
--   navigator  - telescope picker over this config         :NicolaEdit
--   scratch    - per-project floating scratchpad           :NicolaScratch
--   ailog      - record :Gen AI invocations to disk        :NicolaAILog
--
-- Suggested keymaps (defined in lua/nicola/keymaps.lua):
--   <leader>?     toggle cheatsheet
--   <leader>nc    open config navigator
--   <leader>nr    reload current Lua module
--   <leader>ns    toggle scratchpad
--   <leader>nS    list scratchpads
--   <leader>nl    open today's AI log
--   <leader>nL    grep AI logs

local M = {}

local function safe_setup(name)
    local ok, mod = pcall(require, "nicola.tools." .. name)
    if not ok then
        vim.notify(("nicola.tools.%s failed to load: %s"):format(name, mod),
            vim.log.levels.ERROR)
        return
    end
    if type(mod.setup) == "function" then
        local ok2, err = pcall(mod.setup)
        if not ok2 then
            vim.notify(("nicola.tools.%s setup failed: %s"):format(name, err),
                vim.log.levels.ERROR)
        end
    end
end

function M.setup()
    safe_setup("cheats")
    safe_setup("navigator")
    safe_setup("scratch")
    safe_setup("ailog")
end

-- Auto-run on require so init.lua can just `require("nicola.tools")`.
M.setup()

return M
