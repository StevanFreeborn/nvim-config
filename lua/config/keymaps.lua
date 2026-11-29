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

-- ============================================================================
-- Insert mode
-- Only `jj` is mapped: every insert-mode mapping adds `timeoutlen` latency to
-- the keys that start it, and `hh`/`kk`/`lll` made h/j/k/l feel sticky.
-- ============================================================================

map("i", "jj", "<Esc>", { desc = "Escape" })

-- ============================================================================
-- Search
-- ============================================================================

map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlight" })
