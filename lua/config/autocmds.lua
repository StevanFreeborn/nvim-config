-- ============================================================================
-- Yank / paste highlight
--
-- 0.13 replaces vim.hl.on_yank() with vim.hl.hl_op() and adds TextPutPost.
-- Keep the old yank-only behavior on 0.12.
-- ============================================================================

local highlight_text = vim.hl.hl_op or vim.hl.on_yank
local highlight_events = vim.hl.hl_op and { "TextYankPost", "TextPutPost" } or { "TextYankPost" }

vim.api.nvim_create_autocmd(highlight_events, {
  group = vim.api.nvim_create_augroup("UserTextHighlight", { clear = true }),
  callback = function()
    highlight_text({ higroup = "IncSearch", timeout = 150 })
  end,
})

-- ============================================================================
-- LSP preview floats
--
-- open_floating_preview() sets conceallevel=2 with concealcursor='', so the
-- cursor line reveals the raw markdown of a hover. Keep it concealed while the
-- cursor is inside the float.
-- ============================================================================

vim.api.nvim_create_autocmd("WinEnter", {
  group = vim.api.nvim_create_augroup("UserHoverConceal", { clear = true }),
  callback = function()
    if vim.bo.buftype == "nofile" and vim.bo.filetype == "markdown" then
      vim.wo.concealcursor = "nvic"
    end
  end,
})

-- ============================================================================
-- LSP buffer-local keymaps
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

    local function telescope_lsp(picker)
      return function()
        require("telescope.builtin")[picker]()
      end
    end

    vim.keymap.set("n", "gd", telescope_lsp("lsp_definitions"), opts("Go to definition"))
    vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts("Go to declaration"))
    vim.keymap.set("n", "gi", telescope_lsp("lsp_implementations"), opts("Go to implementation"))
    vim.keymap.set("n", "gy", telescope_lsp("lsp_type_definitions"), opts("Go to type definition"))
    vim.keymap.set("n", "gr", telescope_lsp("lsp_references"), opts("Go to references"))
    vim.keymap.set("n", "K", vim.lsp.buf.hover, opts("Hover documentation"))

    vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts("Code action"))
    vim.keymap.set("n", "<leader>cr", vim.lsp.buf.rename, opts("Rename symbol"))
    vim.keymap.set("n", "<leader>cs", vim.lsp.buf.document_symbol, opts("Document symbols"))
    vim.keymap.set("n", "<leader>cw", vim.lsp.buf.workspace_symbol, opts("Workspace symbols"))
  end,
})
