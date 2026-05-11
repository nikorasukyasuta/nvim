-- nicola.tools.scratch — per-project floating scratchpad.
--
-- Each cwd gets its own markdown file under
-- ~/.local/share/nvim/scratch/<hash>.md, auto-saved on close / buffer
-- leave / VimLeavePre. Toggle with :NicolaScratch (or <leader>ns).
-- Browse every scratchpad you've created with :NicolaScratchList.
--
-- The file is a real on-disk markdown buffer — you can grep it from
-- outside nvim, sync the scratch dir between machines, etc.

local M = {}

local SCRATCH_DIR = vim.fn.stdpath("data") .. "/scratch"

-- ── path mapping ─────────────────────────────────────────────────────────

local function ensure_dir()
    if vim.fn.isdirectory(SCRATCH_DIR) == 0 then
        vim.fn.mkdir(SCRATCH_DIR, "p")
    end
end

local function cwd_hash()
    -- sha256 truncated to 12 chars is plenty for uniqueness across the
    -- handful of project dirs a human typically uses, while keeping the
    -- filename short enough to autocomplete.
    return vim.fn.sha256(vim.fn.getcwd()):sub(1, 12)
end

local function scratch_path()
    return SCRATCH_DIR .. "/" .. cwd_hash() .. ".md"
end

-- ── lifecycle ────────────────────────────────────────────────────────────

local function ensure_header(path)
    if vim.fn.filereadable(path) == 1 then return end
    local cwd = vim.fn.getcwd()
    local now = os.date("%Y-%m-%d %H:%M")
    local lines = {
        "# Scratchpad",
        "",
        "**Project:** `" .. cwd .. "`  ",
        "**Created:** " .. now,
        "",
        "---",
        "",
        "",
    }
    vim.fn.writefile(lines, path)
end

local state = { win = nil, buf = nil }

local function close_win()
    if state.win and vim.api.nvim_win_is_valid(state.win) then
        -- Save before closing.
        if state.buf and vim.api.nvim_buf_is_valid(state.buf)
            and vim.bo[state.buf].modified then
            vim.api.nvim_buf_call(state.buf, function() vim.cmd("silent! write") end)
        end
        vim.api.nvim_win_close(state.win, true)
    end
    state.win = nil
end

function M.open()
    ensure_dir()
    local path = scratch_path()
    ensure_header(path)

    if state.win and vim.api.nvim_win_is_valid(state.win) then
        vim.api.nvim_set_current_win(state.win)
        return
    end

    -- Load buffer for `path` (or re-use if already loaded).
    local bufnr = vim.fn.bufnr(path, true)
    vim.bo[bufnr].bufhidden = "hide"
    vim.bo[bufnr].filetype  = "markdown"
    -- Load contents.
    if vim.fn.bufloaded(bufnr) == 0 then vim.fn.bufload(bufnr) end
    state.buf = bufnr

    local width  = math.min(100, math.floor(vim.o.columns * 0.7))
    local height = math.min(28, math.floor(vim.o.lines * 0.7))
    state.win = vim.api.nvim_open_win(bufnr, true, {
        relative  = "editor",
        width     = width,
        height    = height,
        row       = math.floor((vim.o.lines - height) / 2),
        col       = math.floor((vim.o.columns - width) / 2),
        style     = "minimal",
        border    = "rounded",
        title     = " scratch  " .. vim.fn.getcwd() .. " ",
        title_pos = "center",
    })
    vim.wo[state.win].number         = false
    vim.wo[state.win].relativenumber = false
    vim.wo[state.win].signcolumn     = "no"

    -- Save on leave + provide `q` to close cleanly.
    local group = vim.api.nvim_create_augroup("nicola-scratch-" .. bufnr, { clear = true })
    vim.api.nvim_create_autocmd({ "BufLeave", "FocusLost" }, {
        group = group, buffer = bufnr,
        callback = function()
            if vim.bo[bufnr].modified then
                vim.api.nvim_buf_call(bufnr, function() vim.cmd("silent! write") end)
            end
        end,
    })
    vim.keymap.set("n", "q", function() close_win() end,
        { buffer = bufnr, nowait = true, desc = "Scratch: close" })
end

function M.toggle()
    if state.win and vim.api.nvim_win_is_valid(state.win) then
        close_win()
    else
        M.open()
    end
end

-- ── list / picker over every scratchpad on disk ──────────────────────────

local function file_caption(path)
    local f = io.open(path, "r")
    if not f then return "" end
    local contents = f:read(2048) or ""
    f:close()
    local project = contents:match("%*%*Project:%*%*%s*`([^`]+)`")
    return project or "?"
end

function M.list()
    ensure_dir()
    local files = vim.fn.globpath(SCRATCH_DIR, "*.md", true, true)
    if #files == 0 then
        vim.notify("No scratchpads yet. Open one with :NicolaScratch", vim.log.levels.INFO)
        return
    end

    local ok, _ = pcall(require, "telescope")
    if not ok then
        -- Fallback: dump to quickfix.
        local items = {}
        for _, f in ipairs(files) do
            table.insert(items, { filename = f, text = file_caption(f) })
        end
        vim.fn.setqflist(items, "r")
        vim.cmd("copen")
        return
    end

    local pickers      = require("telescope.pickers")
    local finders      = require("telescope.finders")
    local conf         = require("telescope.config").values
    local previewers   = require("telescope.previewers")

    pickers.new({}, {
        prompt_title = "Scratchpads",
        finder = finders.new_table({
            results = files,
            entry_maker = function(path)
                local proj = file_caption(path)
                return {
                    value   = path,
                    path    = path,
                    display = ("%-50s  %s"):format(vim.fn.fnamemodify(path, ":t"), proj),
                    ordinal = proj .. " " .. path,
                }
            end,
        }),
        sorter   = conf.generic_sorter({}),
        previewer = previewers.cat.new({}),
    }):find()
end

function M.setup()
    vim.api.nvim_create_user_command("NicolaScratch", M.toggle,
        { desc = "Toggle the project scratchpad" })
    vim.api.nvim_create_user_command("NicolaScratchList", M.list,
        { desc = "List all scratchpads across projects" })

    -- Best-effort save on quit, in case the window was open.
    vim.api.nvim_create_autocmd("VimLeavePre", {
        group = vim.api.nvim_create_augroup("nicola-scratch-leave", { clear = true }),
        callback = function()
            if state.buf and vim.api.nvim_buf_is_valid(state.buf)
                and vim.bo[state.buf].modified then
                vim.api.nvim_buf_call(state.buf, function() vim.cmd("silent! write") end)
            end
        end,
    })
end

return M
