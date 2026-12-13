local map = vim.keymap.set

-- ============================================================================
-- Clipboard
-- ============================================================================

map({ "n", "v" }, "<leader>y", '"+y', { desc = "Yank to system clipboard" })

-- ============================================================================
-- UI toggles
-- ============================================================================

map("n", "<leader>uw", function()
  vim.wo.wrap = not vim.wo.wrap
end, { desc = "Toggle word wrap" })

map("n", "<leader>ur", "<cmd>restart<cr>", { desc = "Restart Neovim" })

-- ============================================================================
-- Insert mode
-- Only `jj` is mapped: an insert-mode mapping adds `timeoutlen` latency to the
-- keys that begin it, so `hh`/`kk`/`lll` made h/j/k/l feel sticky.
-- ============================================================================

map("i", "jj", "<Esc>", { desc = "Escape" })

-- ============================================================================
-- Search
-- ============================================================================

map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlight" })

-- ============================================================================
-- LSP defaults cleanup
-- Clear Neovim 0.11+ default `gr*` LSP mappings so buffer-local `gr`
-- (references) fires immediately without waiting for `timeoutlen`.
-- ============================================================================

for _, lhs in ipairs({ "grn", "gra", "grr", "gri", "grt" }) do
  pcall(vim.keymap.del, "n", lhs)
end
pcall(vim.keymap.del, "x", "gra")
