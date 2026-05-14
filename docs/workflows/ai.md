# Workflow: Local AI

Everything runs against your own Ollama instance — no API key, no
data leaving the machine. Two distinct experiences from two distinct
models:

| Plugin       | Style                             | Model type     | Trigger                |
| ------------ | --------------------------------- | -------------- | ---------------------- |
| **llm.nvim** | Inline ghost-text (Copilot-style) | `*-base` (FIM) | Automatic, as you type |
| **gen.nvim** | Chat / refactor / explain         | `*-instruct`   | `:Gen ...` or keymaps  |

## One-time setup

```sh
ollama serve &       # or: systemctl --user enable --now ollama
ollama pull qwen2.5-coder:1.5b-base
ollama pull qwen2.5-coder:7b-instruct
```

Model names are defined at the top of `lua/nicola/plugins/ai.lua` —
change them there and restart nvim.

## Inline suggestions (llm.nvim)

Pause typing in a code buffer. After ~250 ms a dim ghost-text
suggestion appears at the cursor.

| Key          | Mode | Action                                               |
| ------------ | ---- | ---------------------------------------------------- |
| `<C-y>`      | i    | Accept the suggestion                                |
| `<C-]>`      | i    | Dismiss it                                           |
| `<C-g>`      | i    | Force-request a suggestion now                       |
| `<leader>at` | n    | Toggle auto-suggest on/off (`:LLMToggleAutoSuggest`) |

### How it decides what to suggest

The plugin sends the prefix (before cursor) and the suffix (after
cursor) wrapped in FIM tokens:

```text
<|fim_prefix|>{code before cursor}<|fim_suffix|>{code after cursor}<|fim_middle|>
```

…and treats the model's continuation as the suggestion. **This only
works with models trained for FIM** — that's why we use the `-base`
variant of qwen-coder / deepseek-coder, not `-instruct`.

### When suggestions are mediocre

- **It suggests prose / comments instead of code** → wrong model.
  You loaded an instruct model, not a base model. Pick a `*-base`
  variant.
- **Suggestions cut off mid-token** → bump `request_body.options.num_predict`
  in `ai.lua` (currently 128 tokens).
- **Suggestions are stale** → temperature is 0.2 by default; raise to
  0.4-0.6 for more variety, but accuracy may dip.
- **Too noisy / always offering trivial completions** → raise the
  debounce in `ai.lua` (currently 250 ms) so you stop typing longer
  before it fires.

### Disable in specific filetypes

Edit `enable_suggestions_on_files` in `ai.lua`. The default is `"*"`
(all files). To skip markdown:

```lua
enable_suggestions_on_files = { "*.lua", "*.ts", "*.py", "*.go", "*.rs" },
```

## Chat / refactor (gen.nvim)

Invoke with `:Gen <Prompt>` or via the prompt picker.

| Key          | Mode | Action                       |
| ------------ | ---- | ---------------------------- |
| `<leader>ag` | n/v  | `:Gen` — choose from menu    |
| `<leader>aa` | v    | Ask about selection          |
| `<leader>ar` | v    | Review selection             |
| `<leader>ax` | v    | Refactor / enhance selection |
| `<leader>ac` | n    | Open chat                    |

### Built-in prompts (some of)

| Prompt                                      | Behavior                       |
| ------------------------------------------- | ------------------------------ |
| `Chat`                                      | Free-form conversation.        |
| `Ask`                                       | One-shot Q&A about selection.  |
| `Summarize`                                 | Condense the selection.        |
| `Review_Code`                               | Inline code review.            |
| `Enhance_Code`                              | Refactor (replaces selection). |
| `Enhance_Grammar_Spelling`                  | Prose polish.                  |
| `Make_Concise` / `Make_List` / `Make_Table` | Reformat.                      |

### Extra prompts this config adds

| Prompt         | Behavior                                                                             |
| -------------- | ------------------------------------------------------------------------------------ |
| `Explain_File` | Explanation of the visible buffer's purpose.                                         |
| `Write_Tests`  | Drafts tests for the selection, returned in a new buffer.                            |
| `Fix_Bug`      | Replaces selection with a fixed version (extracts the code block from the response). |

Define your own in `lua/nicola/plugins/ai.lua` after the `gen.setup`
call:

````lua
gen.prompts["Explain_Like_Im_Five"] = {
    prompt = "Explain this code in plain English to a non-programmer.\n\n"
        .. "```$filetype\n$text\n```",
    replace = false,  -- result shown in a float, not pasted
}
````

### Result handling

In the result float / split:

| Key     | Action                    |
| ------- | ------------------------- |
| `q`     | Close result              |
| `<C-r>` | Retry the prompt (re-ask) |

If a prompt has `replace = true`, the result _overwrites_ your
selection. Use this only for prompts where you want the literal code
back (e.g. `Fix_Bug`).

## Picking the right tool for the moment

| Situation                               | Use                                        |
| --------------------------------------- | ------------------------------------------ |
| "What's the next line probably?"        | Inline (llm.nvim) — wait for ghost text.   |
| "Refactor this 20-line block."          | Visual select → `<leader>ax`.              |
| "Why is this slow / wrong?"             | Visual select → `<leader>aa` (`:Gen Ask`). |
| "Write me a test for this function."    | Visual select → `:Gen Write_Tests`.        |
| "Explain this file."                    | `:Gen Explain_File`.                       |
| "I want a back-and-forth conversation." | `<leader>ac` (`:Gen Chat`).                |

## Performance notes

- The first call after `ollama serve` loads the model into RAM/VRAM.
  Expect a noticeable pause (5-30 s depending on size). Subsequent
  calls are fast.
- Two models loaded at once eats memory. If Ollama OOMs:

  ```sh
  ollama ps          # what's loaded
  ollama stop qwen2.5-coder:7b-instruct
  ```

  Or lower model sizes in `ai.lua`.

- llm.nvim's `context_window = 4096` controls how much surrounding code
  is sent. Larger = better context but slower. 4k is a good balance for
  the 1.5b coder model.

## Privacy / Network

- Everything is `localhost:11434`. Nothing leaves the box.
- `ollama serve` listens only on `127.0.0.1` by default. If you've
  changed `OLLAMA_HOST`, update both `url =` and `host = / port =` in
  `ai.lua`.
