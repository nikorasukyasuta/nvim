-- Central keymap definitions.
-- Plugin-specific keymaps that need access to the plugin module
-- (telescope, conform, etc.) still live in their plugin spec file;
-- everything else lives here so it is easy to discover and tweak.

local map = vim.keymap.set
local opts = function(desc) return { silent = true, noremap = true, desc = desc } end

-- ───────────────────────────── Editor basics ─────────────────────────────
map("n", "<Esc>", "<cmd>nohlsearch<CR>", opts("Clear search highlight"))
map("n", "<leader>w", "<cmd>w<CR>", opts("Save file"))
map("n", "<leader>q", "<cmd>q<CR>", opts("Quit window"))
map("n", "<leader>Q", "<cmd>qa!<CR>", opts("Quit all (force)"))

-- Better up/down for wrapped lines
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })

-- Keep cursor centered on big jumps / search
map("n", "<C-d>", "<C-d>zz", opts("Half page down (centered)"))
map("n", "<C-u>", "<C-u>zz", opts("Half page up (centered)"))
map("n", "n", "nzzzv", opts("Next search match (centered)"))
map("n", "N", "Nzzzv", opts("Prev search match (centered)"))

-- Stay in indent mode after shifting
map("v", "<", "<gv", opts("Indent left, stay selected"))
map("v", ">", ">gv", opts("Indent right, stay selected"))

-- Move highlighted lines up/down
map("v", "J", ":m '>+1<CR>gv=gv", opts("Move selection down"))
map("v", "K", ":m '<-2<CR>gv=gv", opts("Move selection up"))

-- Paste without clobbering register
map("x", "<leader>p", [["_dP]], opts("Paste, keep yank register"))

-- ─────────────────────────────── Windows ─────────────────────────────────
map("n", "<C-h>", "<C-w>h", opts("Window: left"))
map("n", "<C-j>", "<C-w>j", opts("Window: down"))
map("n", "<C-k>", "<C-w>k", opts("Window: up"))
map("n", "<C-l>", "<C-w>l", opts("Window: right"))
map("n", "<leader>sv", "<C-w>v", opts("Split window vertically"))
map("n", "<leader>sh", "<C-w>s", opts("Split window horizontally"))
map("n", "<leader>se", "<C-w>=", opts("Equal window sizes"))
map("n", "<leader>sx", "<cmd>close<CR>", opts("Close current split"))

-- Resize windows
map("n", "<C-Up>", "<cmd>resize +2<CR>", opts("Resize: bigger ↑"))
map("n", "<C-Down>", "<cmd>resize -2<CR>", opts("Resize: smaller ↓"))
map("n", "<C-Left>", "<cmd>vertical resize -2<CR>", opts("Resize: smaller ←"))
map("n", "<C-Right>", "<cmd>vertical resize +2<CR>", opts("Resize: bigger →"))

-- ─────────────────────────────── Buffers ─────────────────────────────────
map("n", "<S-l>", "<cmd>bnext<CR>", opts("Next buffer"))
map("n", "<S-h>", "<cmd>bprevious<CR>", opts("Previous buffer"))
map("n", "<leader>bd", "<cmd>bdelete<CR>", opts("Delete buffer"))
map("n", "<leader>bo", "<cmd>%bd|e#|bd#<CR>", opts("Close other buffers"))

-- ──────────────────────────── File explorer ──────────────────────────────
map("n", "<leader>e", "<cmd>Neotree toggle<CR>", opts("Toggle file tree"))
map("n", "<leader>o", "<cmd>Neotree focus<CR>", opts("Focus file tree"))

-- ────────────────────────────── Diagnostics ──────────────────────────────
map("n", "[d", function() vim.diagnostic.goto_prev() end, opts("Prev diagnostic"))
map("n", "]d", function() vim.diagnostic.goto_next() end, opts("Next diagnostic"))
map("n", "<leader>dl", function() vim.diagnostic.open_float() end, opts("Line diagnostics"))
map("n", "<leader>dq", function() vim.diagnostic.setloclist() end, opts("Diagnostics to loclist"))

-- ──────────────────────── LSP (buffer-local on attach) ───────────────────
vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("nicola-lsp-attach", { clear = true }),
    callback = function(ev)
        local b = { buffer = ev.buf, silent = true, noremap = true }
        local function bmap(mode, lhs, rhs, desc)
            b.desc = desc
            vim.keymap.set(mode, lhs, rhs, b)
        end
        bmap("n", "gd", vim.lsp.buf.definition, "LSP: go to definition")
        bmap("n", "gD", vim.lsp.buf.declaration, "LSP: go to declaration")
        bmap("n", "gr", vim.lsp.buf.references, "LSP: references")
        bmap("n", "gi", vim.lsp.buf.implementation, "LSP: implementation")
        bmap("n", "gt", vim.lsp.buf.type_definition, "LSP: type definition")
        bmap("n", "K", vim.lsp.buf.hover, "LSP: hover")
        bmap("n", "<leader>rn", vim.lsp.buf.rename, "LSP: rename symbol")
        bmap({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, "LSP: code action")
        bmap("n", "<leader>cs", vim.lsp.buf.signature_help, "LSP: signature help")
    end,
})

-- ───────────────────────────── Terminal ──────────────────────────────────
-- Easier escape from :terminal buffers
map("t", "<Esc>", [[<C-\><C-n>]], opts("Terminal: leave insert mode"))
map("t", "<C-h>", [[<C-\><C-n><C-w>h]], opts("Terminal: window left"))
map("t", "<C-j>", [[<C-\><C-n><C-w>j]], opts("Terminal: window down"))
map("t", "<C-k>", [[<C-\><C-n><C-w>k]], opts("Terminal: window up"))
map("t", "<C-l>", [[<C-\><C-n><C-w>l]], opts("Terminal: window right"))

-- ───────────────────────────── Tests ─────────────────────────────────────
-- Defined here too so they show up in which-key even before neotest loads.
map("n", "<leader>tt", function() require("neotest").run.run() end, opts("Test: nearest"))
map("n", "<leader>tf", function() require("neotest").run.run(vim.fn.expand("%")) end, opts("Test: file"))
map("n", "<leader>td", function() require("neotest").run.run({ strategy = "dap" }) end, opts("Test: debug nearest"))
map("n", "<leader>tl", function() require("neotest").run.run_last() end, opts("Test: rerun last"))
map("n", "<leader>ts", function() require("neotest").summary.toggle() end, opts("Test: summary panel"))
map("n", "<leader>to", function() require("neotest").output.open({ enter = true, auto_close = true }) end,
    opts("Test: output (float)"))
map("n", "<leader>tO", function() require("neotest").output_panel.toggle() end, opts("Test: output panel"))
map("n", "<leader>tx", function() require("neotest").run.stop() end, opts("Test: stop run"))

-- ─────────────────────────────── AI agent ────────────────────────────────
-- Inline ghost-text suggestions are handled automatically by llm.nvim.
-- These are the chat/refactor entry points (gen.nvim).
map({ "n", "v" }, "<leader>ag", ":Gen<CR>", opts("AI: choose prompt"))
map("v", "<leader>aa", ":Gen Ask<CR>", opts("AI: ask about selection"))
map("v", "<leader>ar", ":Gen Review_Code<CR>", opts("AI: review selection"))
map("v", "<leader>ax", ":Gen Enhance_Code<CR>", opts("AI: refactor selection"))
map("n", "<leader>ac", ":Gen Chat<CR>", opts("AI: open chat"))
-- llm.nvim inline-completion controls
map("n", "<leader>at", "<cmd>LLMToggleAutoSuggest<CR>", opts("AI: toggle auto-suggest"))
map("i", "<C-g>", "<cmd>LLMSuggestion<CR>", opts("AI: request suggestion"))

-- ───────────────────────────── Misc plugins ──────────────────────────────
map("n", "<leader>gg", "<cmd>LazyGit<CR>", opts("Open LazyGit"))
map("n", "<leader>xx", "<cmd>Trouble diagnostics toggle<CR>", opts("Trouble: diagnostics"))
map("n", "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<CR>", opts("Trouble: buffer diagnostics"))
map("n", "<leader>xs", "<cmd>Trouble symbols toggle focus=false<CR>", opts("Trouble: symbols"))
map("n", "<leader>xl", "<cmd>Trouble lsp toggle focus=false win.position=right<CR>", opts("Trouble: LSP refs"))
map("n", "<leader>xq", "<cmd>Trouble qflist toggle<CR>", opts("Trouble: quickfix"))
map("n", "<leader>xt", "<cmd>TodoTelescope<CR>", opts("Trouble: TODOs"))

-- ───────────────────────── Nicola tools (custom plugins) ────────────────
map("n", "<leader>?",  "<cmd>NicolaCheats<CR>",      opts("Cheatsheet (Nicola tools)"))
map("n", "<leader>nc", "<cmd>NicolaEdit<CR>",        opts("Config navigator"))
map("n", "<leader>nr", "<cmd>NicolaReload<CR>",      opts("Reload current Lua module"))
map("n", "<leader>ns", "<cmd>NicolaScratch<CR>",     opts("Scratchpad (toggle)"))
map("n", "<leader>nS", "<cmd>NicolaScratchList<CR>", opts("Scratchpads (list all)"))
map("n", "<leader>nl", "<cmd>NicolaAILog<CR>",       opts("AI log (today)"))
map("n", "<leader>nL", "<cmd>NicolaAILogList<CR>",   opts("AI logs (all)"))
map("n", "<leader>ng", "<cmd>NicolaAISearch<CR>",    opts("AI log: search"))
map("n", "<leader>nn", "<cmd>NicolaAINote<CR>",      opts("AI log: add note"))

-- Harpoon — quick jump file marks
map("n", "<leader>ha", function() require("harpoon"):list():add() end, opts("Harpoon: add file"))
map("n", "<leader>hh", function()
    local h = require("harpoon"); h.ui:toggle_quick_menu(h:list())
end, opts("Harpoon: menu"))
map("n", "<leader>1", function() require("harpoon"):list():select(1) end, opts("Harpoon: file 1"))
map("n", "<leader>2", function() require("harpoon"):list():select(2) end, opts("Harpoon: file 2"))
map("n", "<leader>3", function() require("harpoon"):list():select(3) end, opts("Harpoon: file 3"))
map("n", "<leader>4", function() require("harpoon"):list():select(4) end, opts("Harpoon: file 4"))
