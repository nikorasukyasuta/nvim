-- nicola.tools.navigator — telescope picker over this config's own files.
--
-- Lists every file under ~/.config/nvim/lua/nicola/ and ~/.config/nvim/docs/
-- with a one-line "what's in here" caption. Adds two custom actions on top
-- of the default <CR> open:
--
--   <C-r>   Reload the Lua module under the cursor (clears require cache,
--           re-runs the module). Only works for files under lua/.
--   <C-d>   Open the matching doc file (jumps lua/nicola/plugins/X.lua →
--           docs/plugins.md, etc.)
--
-- Public API:
--   require("nicola.tools.navigator").open()
--
-- Bound to :NicolaEdit and (suggested) <leader>nc.

local M = {}

local CONFIG_ROOT = vim.fn.stdpath("config")

-- ── catalog (what to list) ───────────────────────────────────────────────

local function list_files()
    local roots = {
        { dir = "lua/nicola",      tag = "lua"      },
        { dir = "docs",            tag = "doc"      },
        { dir = "doc",             tag = "help"     },
    }
    local entries = {}

    for _, r in ipairs(roots) do
        local root = CONFIG_ROOT .. "/" .. r.dir
        if vim.fn.isdirectory(root) == 1 then
            -- `glob` with the `**/*` pattern + nosuf + list-mode gives us
            -- a recursive file enumeration without a shell call.
            local files = vim.fn.globpath(root, "**/*", true, true)
            for _, f in ipairs(files) do
                if vim.fn.isdirectory(f) == 0 then
                    local rel = f:sub(#CONFIG_ROOT + 2)
                    table.insert(entries, { path = f, rel = rel, tag = r.tag })
                end
            end
        end
    end

    table.sort(entries, function(a, b) return a.rel < b.rel end)
    return entries
end

-- Captions: first non-comment Lua line / first markdown heading. Cheap to
-- compute; only the first line of every file is read.
local function caption(path)
    local f = io.open(path, "r")
    if not f then return "" end
    local line1, line2 = f:read("*l"), f:read("*l")
    f:close()
    line1 = line1 or ""
    if path:match("%.lua$") then
        -- prefer the first `-- description` comment
        if line1:match("^%-%-%s*(.+)") then
            return line1:match("^%-%-%s*(.+)")
        end
        if line2 and line2:match("^%-%-%s*(.+)") then
            return line2:match("^%-%-%s*(.+)")
        end
        return ""
    elseif path:match("%.md$") then
        if line1:match("^# (.+)") then return line1:match("^# (.+)") end
        return ""
    elseif path:match("%.txt$") then
        return (line1:gsub("%*[^*]+%*%s*", ""):gsub("^%s+", ""))
    end
    return ""
end

-- ── reload helper ────────────────────────────────────────────────────────

local function lua_module_for(path)
    -- /home/x/.config/nvim/lua/nicola/keymaps.lua  →  nicola.keymaps
    local lua_root = CONFIG_ROOT .. "/lua/"
    if path:sub(1, #lua_root) ~= lua_root then return nil end
    local rel = path:sub(#lua_root + 1):gsub("%.lua$", "")
    return (rel:gsub("/", "."))
end

local function reload(path)
    local mod = lua_module_for(path)
    if not mod then
        vim.notify("Not a Lua module: " .. path, vim.log.levels.WARN)
        return
    end
    package.loaded[mod] = nil
    local ok, err = pcall(require, mod)
    if ok then
        vim.notify("Reloaded " .. mod, vim.log.levels.INFO)
    else
        vim.notify("Reload failed: " .. tostring(err), vim.log.levels.ERROR)
    end
end

-- Pair lua/nicola/plugins/X.lua  ↔  docs/plugins.md (rough match).
local function sibling_doc(path)
    local mappings = {
        ["lua/nicola/keymaps.lua"]        = "docs/keymaps.md",
        ["lua/nicola/settings.lua"]       = "docs/overview.md",
        ["lua/nicola/lazy.lua"]           = "docs/overview.md",
        ["lua/nicola/tools/cheats.lua"]   = "docs/plugins.md",
        ["lua/nicola/tools/navigator.lua"] = "docs/plugins.md",
        ["lua/nicola/tools/scratch.lua"]  = "docs/plugins.md",
        ["lua/nicola/tools/ailog.lua"]    = "docs/plugins.md",
    }
    local rel = path:sub(#CONFIG_ROOT + 2)
    if mappings[rel] then return CONFIG_ROOT .. "/" .. mappings[rel] end
    if rel:match("^lua/nicola/plugins/") then return CONFIG_ROOT .. "/docs/plugins.md" end
    return nil
end

-- ── telescope picker ─────────────────────────────────────────────────────

function M.open()
    local ok, telescope = pcall(require, "telescope")
    if not ok then
        vim.notify("telescope.nvim is required for :NicolaEdit", vim.log.levels.ERROR)
        return
    end

    local pickers     = require("telescope.pickers")
    local finders     = require("telescope.finders")
    local conf        = require("telescope.config").values
    local actions     = require("telescope.actions")
    local action_state = require("telescope.actions.state")
    local previewers  = require("telescope.previewers")

    local entries = list_files()

    pickers.new({}, {
        prompt_title = "Nicola config",
        finder = finders.new_table({
            results = entries,
            entry_maker = function(e)
                local label = ("[%-4s] %-44s %s"):format(e.tag, e.rel, caption(e.path))
                return {
                    value   = e,
                    path    = e.path,
                    display = label,
                    ordinal = e.rel .. " " .. caption(e.path),
                }
            end,
        }),
        sorter   = conf.generic_sorter({}),
        previewer = previewers.cat.new({}),
        attach_mappings = function(prompt_bufnr, map)
            map({ "i", "n" }, "<C-r>", function()
                local sel = action_state.get_selected_entry()
                if sel then reload(sel.value.path) end
            end)
            map({ "i", "n" }, "<C-d>", function()
                local sel = action_state.get_selected_entry()
                if not sel then return end
                local doc = sibling_doc(sel.value.path)
                if doc then
                    actions.close(prompt_bufnr)
                    vim.cmd.edit(vim.fn.fnameescape(doc))
                else
                    vim.notify("No sibling doc for " .. sel.value.rel, vim.log.levels.WARN)
                end
            end)
            return true
        end,
    }):find()
end

-- Reload the *current* buffer's module. Pairs with <leader>nr.
function M.reload_current()
    local path = vim.api.nvim_buf_get_name(0)
    if path == "" then
        vim.notify("Buffer has no file", vim.log.levels.WARN)
        return
    end
    reload(path)
end

function M.setup()
    vim.api.nvim_create_user_command("NicolaEdit", M.open,
        { desc = "Edit a file inside this nvim config" })
    vim.api.nvim_create_user_command("NicolaReload", M.reload_current,
        { desc = "Reload the Lua module in the current buffer" })
end

return M
