-- nicola.tools.cheats — floating-window keymap cheatsheet.
--
-- Enumerates every keymap currently registered (across all modes),
-- groups by <leader> namespace + free-standing keys, and renders a
-- filterable floating window. Reads live nvim state, so anything any
-- plugin registers shows up automatically.
--
-- Public API:
--   require("nicola.tools.cheats").open()
--   require("nicola.tools.cheats").close()
--   require("nicola.tools.cheats").toggle()
--
-- Bound to :NicolaCheats and (suggested) <leader>?.

local M = {}

local MODES = { "n", "i", "v", "x", "t", "s" }

-- ── helpers ──────────────────────────────────────────────────────────────

local function leader_str()
    -- `vim.g.mapleader` is the configured leader char; default to " " (space)
    return vim.g.mapleader == nil and " " or tostring(vim.g.mapleader)
end

local function pretty_leader(lhs)
    -- nvim normalizes leader to its literal char in get_keymap, so a leader
    -- of <Space> shows up as " " in lhs. Replace it for display.
    local L = leader_str()
    if L == " " and lhs:sub(1, 1) == " " then
        return "<leader>" .. lhs:sub(2)
    end
    return lhs
end

local function collect()
    -- Returns: { [group_label] = { {mode, lhs, desc}, ... }, ... }
    local groups = {}
    local seen = {}

    for _, mode in ipairs(MODES) do
        for _, km in ipairs(vim.api.nvim_get_keymap(mode)) do
            local lhs = km.lhs
            local desc = km.desc or ""
            local key = mode .. "::" .. lhs
            if seen[key] then goto continue end
            seen[key] = true

            local L = leader_str()
            local is_leader = (lhs:sub(1, #L) == L)
            local group
            if is_leader then
                -- Group by the character right after leader.
                local second = lhs:sub(#L + 1, #L + 1)
                if second == "" then
                    group = "<leader>"
                else
                    group = "<leader>" .. second
                end
            else
                group = "Other"
            end

            groups[group] = groups[group] or {}
            table.insert(groups[group], {
                mode = mode,
                lhs  = pretty_leader(lhs),
                desc = desc ~= "" and desc or "(no description)",
            })
            ::continue::
        end
    end

    -- Stable sort: by lhs inside each group.
    for _, items in pairs(groups) do
        table.sort(items, function(a, b)
            if a.lhs == b.lhs then return a.mode < b.mode end
            return a.lhs < b.lhs
        end)
    end
    return groups
end

-- Human-readable labels for known <leader>X namespaces. Falls back to the
-- raw prefix if we don't have a label for it.
local GROUP_LABELS = {
    ["<leader>a"]  = "AI",
    ["<leader>b"]  = "Buffers",
    ["<leader>c"]  = "Code",
    ["<leader>d"]  = "Diagnostics",
    ["<leader>f"]  = "Find / Format",
    ["<leader>g"]  = "Git",
    ["<leader>h"]  = "Harpoon",
    ["<leader>n"]  = "Nicola tools",
    ["<leader>r"]  = "Rename",
    ["<leader>s"]  = "Splits",
    ["<leader>t"]  = "Tests",
    ["<leader>x"]  = "Trouble",
    ["<leader>1"]  = "Harpoon slots",
    ["<leader>2"]  = "Harpoon slots",
    ["<leader>3"]  = "Harpoon slots",
    ["<leader>4"]  = "Harpoon slots",
    ["<leader>\\"] = "Terminal",
    ["<leader>"]   = "Bare leader",
    ["Other"]      = "Other (no leader)",
}

local function render_lines(groups, filter)
    local lines = {}
    local hl = {} -- { {line_idx, hl_group}, ... }
    filter = (filter or ""):lower()

    table.insert(lines, "  Nicola Cheatsheet                    /<filter>  q close  r refresh")
    table.insert(hl, { #lines - 1, "Title" })
    table.insert(lines, "")

    -- Filter line (always visible)
    table.insert(lines, "  filter: " .. (filter == "" and "(none)" or filter))
    table.insert(hl, { #lines - 1, "Comment" })
    table.insert(lines, "")

    -- Sort group names with bare/leader namespaces first, "Other" last.
    local names = vim.tbl_keys(groups)
    table.sort(names, function(a, b)
        if a == "Other" then return false end
        if b == "Other" then return true end
        return a < b
    end)

    local total = 0
    for _, gname in ipairs(names) do
        local items = groups[gname]
        -- Apply filter inside the group first.
        local filtered = {}
        for _, it in ipairs(items) do
            local hay = (it.lhs .. " " .. it.desc .. " " .. it.mode):lower()
            if filter == "" or hay:find(filter, 1, true) then
                table.insert(filtered, it)
            end
        end
        if #filtered == 0 then goto next_group end

        local label = GROUP_LABELS[gname] or gname
        table.insert(lines, ("  [%s]  %s"):format(gname, label))
        table.insert(hl, { #lines - 1, "Function" })

        for _, it in ipairs(filtered) do
            -- Pad lhs to a column.
            local lhs_col = it.lhs
            if #lhs_col < 20 then lhs_col = lhs_col .. string.rep(" ", 20 - #lhs_col) end
            table.insert(lines, ("    %s  %s  %s"):format(lhs_col, it.mode, it.desc))
            total = total + 1
        end
        table.insert(lines, "")
        ::next_group::
    end

    if total == 0 then
        table.insert(lines, "  (no matches)")
        table.insert(hl, { #lines - 1, "WarningMsg" })
    end
    return lines, hl
end

-- ── window ───────────────────────────────────────────────────────────────

local state = { buf = nil, win = nil, filter = "" }

local function close()
    if state.win and vim.api.nvim_win_is_valid(state.win) then
        vim.api.nvim_win_close(state.win, true)
    end
    if state.buf and vim.api.nvim_buf_is_valid(state.buf) then
        vim.api.nvim_buf_delete(state.buf, { force = true })
    end
    state.buf, state.win = nil, nil
end

local function redraw()
    if not (state.buf and vim.api.nvim_buf_is_valid(state.buf)) then return end
    local lines, hl = render_lines(collect(), state.filter)
    vim.bo[state.buf].modifiable = true
    vim.api.nvim_buf_set_lines(state.buf, 0, -1, false, lines)
    vim.bo[state.buf].modifiable = false
    local ns = vim.api.nvim_create_namespace("nicola_cheats")
    vim.api.nvim_buf_clear_namespace(state.buf, ns, 0, -1)
    for _, h in ipairs(hl) do
        vim.api.nvim_buf_add_highlight(state.buf, ns, h[2], h[1], 0, -1)
    end
end

local function set_filter()
    vim.ui.input({ prompt = "Filter: ", default = state.filter }, function(input)
        state.filter = input or ""
        redraw()
    end)
end

function M.open()
    if state.win and vim.api.nvim_win_is_valid(state.win) then
        vim.api.nvim_set_current_win(state.win)
        return
    end
    state.buf = vim.api.nvim_create_buf(false, true)
    vim.bo[state.buf].bufhidden = "wipe"
    vim.bo[state.buf].filetype  = "nicola-cheats"

    local width  = math.min(110, math.floor(vim.o.columns * 0.9))
    local height = math.min(40, math.floor(vim.o.lines * 0.85))
    state.win = vim.api.nvim_open_win(state.buf, true, {
        relative = "editor",
        width    = width,
        height   = height,
        row      = math.floor((vim.o.lines - height) / 2),
        col      = math.floor((vim.o.columns - width) / 2),
        style    = "minimal",
        border   = "rounded",
        title    = " Nicola Cheatsheet ",
        title_pos = "center",
    })
    vim.wo[state.win].cursorline = true
    vim.wo[state.win].wrap       = false

    local function bmap(lhs, fn) vim.keymap.set("n", lhs, fn, { buffer = state.buf, nowait = true, silent = true }) end
    bmap("q",     close)
    bmap("<Esc>", close)
    bmap("/",     set_filter)
    bmap("r",     redraw)
    bmap("c",     function() state.filter = ""; redraw() end)

    redraw()
end

M.close = close

function M.toggle()
    if state.win and vim.api.nvim_win_is_valid(state.win) then
        close()
    else
        M.open()
    end
end

function M.setup()
    vim.api.nvim_create_user_command("NicolaCheats", M.toggle, { desc = "Toggle Nicola keymap cheatsheet" })
end

return M
