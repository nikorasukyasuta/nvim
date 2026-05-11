-- LazyGit: full TUI git client invoked from inside neovim.
-- Requires the `lazygit` binary on PATH (https://github.com/jesseduffield/lazygit).
-- Keymap: <leader>gg (see lua/nicola/keymaps.lua).

return {
    "kdheepak/lazygit.nvim",
    cmd = { "LazyGit", "LazyGitConfig", "LazyGitFilter", "LazyGitFilterCurrentFile" },
    dependencies = { "nvim-lua/plenary.nvim" },
}
