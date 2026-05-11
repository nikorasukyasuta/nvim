-- nicola.tools.ailog — record every :Gen AI invocation to disk.
--
-- Logs live at:
--   ~/.local/share/nvim/ai-log/<project>/<YYYY-MM-DD>.md
--
-- `<project>` is the basename of the cwd at the time of the call.
-- Each entry records: timestamp, prompt name, filetype, file path,
-- the selected text (truncated), and any extra opts gen.nvim passes.
-- The model's *response* is NOT recorded — that would need streaming
-- the chat completion ourselves, which we'd rather leave to gen.nvim.
-- The log is for "what did I ask, and where".
--
-- Public API:
--   require("nicola.tools.ailog").record(opts)   -- usually auto-hooked
--   :NicolaAILog          open today's log
--   :NicolaAILogList      pick from past logs (telescope)
--   :NicolaAISearch q     project-grep across all logs
--   :NicolaAINote text    add a free-form note to today's log

local M = {}

local LOG_ROOT = vim.fn.stdpath("data") .. "/ai-log"

local function ensure_dir(p)
    if vim.fn.isdirectory(p) == 0 then vim.fn.mkdir(p, "p") end
end

local function project_name()
    return vim.fn.fnamemodify(vim.fn.getcwd(), ":t")
end

local function today_path()
    local project_dir = LOG_ROOT .. "/" .. project_name()
    ensure_dir(project_dir)
    return project_dir .. "/" .. os.date("%Y-%m-%d") .. ".md"
end

local function ensure_header(path)
    if vim.fn.filereadable(path) == 1 then return end
    local cwd = vim.fn.getcwd()
    vim.fn.writefile({
        "# AI Log — " .. os.date("%Y-%m-%d"),
        "",
        "**Project:** `" .. cwd .. "`",
        "",
    }, path)
end

local function append(lines)
    local path = today_path()
    ensure_header(path)
    local f = io.open(path, "a")
    if not f then
        vim.notify("ai-log: cannot append to " .. path, vim.log.levels.ERROR)
        return
    end
    for _, l in ipairs(lines) do f:write(l, "\n") end
    f:close()
end

-- ── recording ────────────────────────────────────────────────────────────

local function truncate(s, n)
    if not s or s == "" then return "" end
    if #s <= n then return s end
    return s:sub(1, n) .. "  …(" .. (#s - n) .. " more chars)"
end

-- Called by the gen.nvim hook (and by :NicolaAINote).
function M.record(opts)
    opts = opts or {}
    local entry = {
        "",
        ("## %s   %s"):format(
            os.date("%H:%M:%S"),
            opts.prompt_name or opts.kind or "Gen"
        ),
        "",
    }

    local file = vim.api.nvim_buf_get_name(0)
    if file ~= "" then
        table.insert(entry, ("- file: `%s`"):format(vim.fn.fnamemodify(file, ":~:.")))
    end
    if vim.bo.filetype ~= "" then
        table.insert(entry, ("- filetype: `%s`"):format(vim.bo.filetype))
    end
    if opts.model then
        table.insert(entry, ("- model: `%s`"):format(opts.model))
    end
    if opts.note then
        table.insert(entry, ("- note: %s"):format(opts.note))
    end

    -- Try to read the current selection (visual-mode marks) or the
    -- current line.
    local sel
    local ok_sel = pcall(function()
        local s = vim.fn.getpos("'<")
        local e = vim.fn.getpos("'>")
        if s[2] > 0 and e[2] > 0 and (s[2] ~= e[2] or s[3] ~= e[3]) then
            local lines = vim.api.nvim_buf_get_lines(0, s[2] - 1, e[2], false)
            sel = table.concat(lines, "\n")
        end
    end)
    if not ok_sel then sel = nil end

    if sel and sel ~= "" then
        table.insert(entry, "")
        table.insert(entry, "```" .. (vim.bo.filetype or ""))
        for _, l in ipairs(vim.split(truncate(sel, 2000), "\n")) do
            table.insert(entry, l)
        end
        table.insert(entry, "```")
    end

    append(entry)
end

-- ── viewing ──────────────────────────────────────────────────────────────

function M.open_today()
    local path = today_path()
    ensure_header(path)
    vim.cmd.edit(vim.fn.fnameescape(path))
end

function M.list()
    ensure_dir(LOG_ROOT)
    local files = vim.fn.globpath(LOG_ROOT, "**/*.md", true, true)
    if #files == 0 then
        vim.notify("No AI logs yet.", vim.log.levels.INFO)
        return
    end
    local ok, _ = pcall(require, "telescope")
    if not ok then
        vim.fn.setqflist(vim.tbl_map(function(f)
            return { filename = f, text = vim.fn.fnamemodify(f, ":h:t") .. " / " .. vim.fn.fnamemodify(f, ":t") }
        end, files), "r")
        vim.cmd("copen")
        return
    end

    local pickers     = require("telescope.pickers")
    local finders     = require("telescope.finders")
    local conf        = require("telescope.config").values
    local previewers  = require("telescope.previewers")

    pickers.new({}, {
        prompt_title = "AI logs",
        finder = finders.new_table({
            results = files,
            entry_maker = function(path)
                local project = vim.fn.fnamemodify(path, ":h:t")
                local date    = vim.fn.fnamemodify(path, ":t:r")
                return {
                    value   = path,
                    path    = path,
                    display = ("%-20s  %s"):format(project, date),
                    ordinal = project .. " " .. date,
                }
            end,
        }),
        sorter    = conf.generic_sorter({}),
        previewer = previewers.cat.new({}),
    }):find()
end

function M.search(query)
    if not query or query == "" then
        query = vim.fn.input("AI log search: ")
    end
    if not query or query == "" then return end
    ensure_dir(LOG_ROOT)
    local ok, _ = pcall(require, "telescope")
    if ok then
        require("telescope.builtin").live_grep({
            search_dirs   = { LOG_ROOT },
            prompt_title  = "AI log: " .. query,
            default_text  = query,
        })
    else
        vim.cmd(("vimgrep /%s/j %s/**/*.md"):format(
            vim.fn.escape(query, " /"), LOG_ROOT))
        vim.cmd("copen")
    end
end

function M.note(text)
    if not text or text == "" then
        text = vim.fn.input("Note: ")
    end
    if not text or text == "" then return end
    M.record({ prompt_name = "Note", note = text })
    vim.notify("Logged to ai-log", vim.log.levels.INFO)
end

-- ── gen.nvim hook ────────────────────────────────────────────────────────

local function hook_gen()
    local ok, gen = pcall(require, "gen")
    if not ok then return false end

    if gen._nicola_hooked then return true end -- idempotent
    gen._nicola_hooked = true

    -- gen.nvim's `exec` is the funnel: both :Gen and the prompt-picker
    -- end up calling it with the resolved prompt opts.
    local orig = gen.exec
    if type(orig) ~= "function" then return false end
    gen.exec = function(opts)
        pcall(M.record, {
            prompt_name = (opts and (opts.prompt_name or opts.name)) or "Gen",
            model       = opts and opts.model or nil,
        })
        return orig(opts)
    end
    return true
end

function M.setup()
    vim.api.nvim_create_user_command("NicolaAILog", M.open_today,
        { desc = "Open today's AI log" })
    vim.api.nvim_create_user_command("NicolaAILogList", M.list,
        { desc = "List all AI logs" })
    vim.api.nvim_create_user_command("NicolaAISearch", function(o) M.search(o.args) end,
        { nargs = "?", desc = "Grep AI logs for a phrase" })
    vim.api.nvim_create_user_command("NicolaAINote", function(o) M.note(o.args) end,
        { nargs = "?", desc = "Append a free-form note to today's AI log" })

    -- Try to hook gen.nvim now (in case it's already loaded), and again
    -- when it loads via lazy.nvim (cmd = "Gen" → not loaded at startup).
    if not hook_gen() then
        vim.api.nvim_create_autocmd("User", {
            pattern = "LazyLoad",
            callback = function(ev)
                if ev.data == "gen.nvim" then hook_gen() end
            end,
        })
    end
end

return M
