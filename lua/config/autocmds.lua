-- ============================================================================
-- Yank highlight
-- ============================================================================

vim.api.nvim_create_autocmd("TextYankPost", {
  group = vim.api.nvim_create_augroup("UserYankHighlight", { clear = true }),
  callback = function()
    pcall(vim.hl.on_yank, { higroup = "IncSearch", timeout = 150 })
  end,
})

-- ============================================================================
-- LSP buffer-local keymaps
--
-- Registered once per buffer on attach. Previously the FileType fold autocmd
-- and the BufWritePre go autocmd were created *inside* this callback, which
-- leaked a new autocmd on every attach.
-- ============================================================================

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("UserLspAttach", { clear = true }),
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)

    if not client then
      return
    end

    local function opts(desc)
      return { buffer = ev.buf, desc = desc }
    end

    vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts("Go to definition"))
    vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts("Go to declaration"))
    vim.keymap.set("n", "gi", vim.lsp.buf.implementation, opts("Go to implementation"))
    vim.keymap.set("n", "gr", vim.lsp.buf.references, opts("Go to references"))
    vim.keymap.set("n", "K", vim.lsp.buf.hover, opts("Hover documentation"))

    vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts("Code action"))
    vim.keymap.set("n", "<leader>cr", vim.lsp.buf.rename, opts("Rename symbol"))
    vim.keymap.set("n", "<leader>cs", vim.lsp.buf.document_symbol, opts("Document symbols"))
    vim.keymap.set("n", "<leader>cw", vim.lsp.buf.workspace_symbol, opts("Workspace symbols"))
  end,
})
