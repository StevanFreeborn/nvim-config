-- Go indentation. `gofmt` emits real tabs, so expandtab must be off even
-- though the rest of the config uses 2 spaces.
--
-- This lives in after/ftplugin because $VIMRUNTIME/ftplugin/go.vim also sets
-- these (via `go_recommended_style`) and loads after ftplugin/ in the runtimepath.
vim.opt_local.expandtab = false
vim.opt_local.tabstop = 4
vim.opt_local.shiftwidth = 4
vim.opt_local.softtabstop = 0

-- gopls organizes imports; conform runs gofmt afterwards.
local group = vim.api.nvim_create_augroup("UserGoOrganizeImports_" .. vim.api.nvim_get_current_buf(), { clear = true })

vim.api.nvim_create_autocmd("BufWritePre", {
  group = group,
  buffer = 0,
  callback = function()
    if #vim.lsp.get_clients({ bufnr = 0 }) == 0 then
      return
    end

    vim.lsp.buf.code_action({
      context = { only = { "source.organizeImports" } },
      apply = true,
    })
  end,
})
