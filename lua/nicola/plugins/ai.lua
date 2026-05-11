-- Local-AI integration. Two complementary plugins, both Ollama-backed:
--
--   huggingface/llm.nvim  - inline ghost-text suggestions (FIM)
--                           Use a *base* / FIM-tuned model (NOT instruct).
--                           Example small/fast: qwen2.5-coder:1.5b-base
--                           Example heavier:    qwen2.5-coder:7b-base
--                           Example deepseek:   deepseek-coder:6.7b-base
--
--   David-Kunz/gen.nvim   - chat/refactor agent via :Gen commands.
--                           Uses an *instruct* model.
--                           Example: qwen2.5-coder:7b-instruct
--                                    llama3.1:8b-instruct
--
-- Prerequisites (run outside Neovim):
--   curl -fsSL https://ollama.com/install.sh | sh
--   ollama pull qwen2.5-coder:1.5b-base
--   ollama pull qwen2.5-coder:7b-instruct
--   ollama serve     (or systemctl --user enable --now ollama)
--
-- ─── DECIDE: pick your two models below ──────────────────────────────────
-- These are sensible mid-range defaults. If you have a small GPU or are
-- CPU-only, swap to the 1.5b base + 3b instruct. If you have a beefy GPU,
-- bump to the 7b/14b range. Leave as-is if unsure.
--
local FIM_MODEL      = "qwen2.5-coder:1.5b-base"
local INSTRUCT_MODEL = "qwen2.5-coder:7b-instruct"
-- ─────────────────────────────────────────────────────────────────────────

return {
    -- ── Inline ghost-text completions ────────────────────────────────────
    {
        "huggingface/llm.nvim",
        event = "VeryLazy",
        opts = {
            backend = "ollama",
            url = "http://localhost:11434",      -- default Ollama port
            model = FIM_MODEL,
            request_body = {
                options = {
                    temperature = 0.2,
                    top_p = 0.95,
                    num_predict = 128,
                },
            },
            -- Fill-in-Middle token template for qwen2.5-coder / deepseek.
            -- If you switch to a non-coder model, update these tokens.
            fim = {
                enabled  = true,
                prefix   = "<|fim_prefix|>",
                middle   = "<|fim_middle|>",
                suffix   = "<|fim_suffix|>",
            },
            -- Suggest as you pause typing.
            enable_suggestions_on_startup = true,
            enable_suggestions_on_files   = "*",
            disable_url_path_completion   = true,
            tokens_to_clear               = { "<|endoftext|>", "<|im_end|>" },
            context_window                = 4096,
            tokenizer                     = nil,
            -- <Tab> is owned by nvim-cmp / LuaSnip; use <C-y> for AI accept
            -- and <C-]> for explicit dismiss so they never collide.
            accept_keymap                 = "<C-y>",
            dismiss_keymap                = "<C-]>",
            debounce_ms                   = 250,
        },
    },

    -- ── Chat / refactor / review agent ───────────────────────────────────
    {
        "David-Kunz/gen.nvim",
        cmd = { "Gen" },
        opts = {
            model         = INSTRUCT_MODEL,
            host          = "localhost",
            port          = "11434",
            quit_map      = "q",
            retry_map     = "<c-r>",
            init          = function(options) pcall(io.popen, "ollama serve > /dev/null 2>&1 &") end,
            command       = function(options)
                local body = { model = options.model, stream = true }
                return "curl --silent --no-buffer -X POST http://"
                    .. options.host .. ":" .. options.port
                    .. "/api/chat -d $body"
            end,
            display_mode  = "float",  -- "float" | "split" | "horizontal-split"
            show_prompt   = false,
            show_model    = true,
            no_auto_close = false,
            debug         = false,
        },
        config = function(_, opts)
            local gen = require("gen")
            gen.setup(opts)

            -- A few extra prompts beyond gen.nvim's defaults.
            gen.prompts["Explain_File"] = {
                prompt = "Explain what this file does, focusing on intent and"
                    .. " any non-obvious bits. Be concise.\n\n```$filetype\n$text\n```",
            }
            gen.prompts["Write_Tests"] = {
                prompt = "Write tests for the following code. Use the testing"
                    .. " framework idiomatic to $filetype. Cover edge cases.\n\n"
                    .. "```$filetype\n$text\n```",
                replace = false,
            }
            gen.prompts["Fix_Bug"] = {
                prompt = "Find and fix the bug in this code. Reply with the"
                    .. " corrected code only, no prose.\n\n```$filetype\n$text\n```",
                replace = true,
                extract = "```$filetype\n(.-)```",
            }
        end,
    },
}
