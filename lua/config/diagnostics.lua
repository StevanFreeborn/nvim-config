local diagnostic = vim.diagnostic
local severity = diagnostic.severity

-- Global diagnostic presentation.
--
-- 0.12 changed the default of `virtual_text` to false, so without this block
-- diagnostics were sign-only. `virtual_lines.current_line` shows the message
-- on its own line for the cursor line only: no clutter.
local virtual_lines = { current_line = true }

-- 0.13 defaults overflow to "auto", which scrolls horizontally instead of
-- wrapping while 'wrap' is off. Force long diagnostic lines to wrap.
if vim.fn.has("nvim-0.13") == 1 then
  virtual_lines.overflow = "wrap"
end

diagnostic.config({
  virtual_text = false,
  virtual_lines = virtual_lines,
  severity_sort = true,
  update_in_insert = false,
  underline = true,
  signs = true,
  float = {
    border = "rounded",
    source = true,
    header = "",
    prefix = "",
  },
  -- 0.12 replaced `jump.float` with `on_jump(diagnostic, bufnr)`.
  jump = {
    on_jump = function(_, bufnr)
      vim.diagnostic.open_float({ bufnr = bufnr })
    end,
  },
})

local function copy_buffer_diagnostics()
  local items = diagnostic.get(0)

  if #items == 0 then
    vim.notify("No diagnostics in buffer", vim.log.levels.INFO)
    return
  end

  local file = vim.fs.basename(vim.api.nvim_buf_get_name(0))
  local lines = vim.tbl_map(function(item)
    return ("%s:%d %s"):format(file, item.lnum + 1, item.message)
  end, items)

  vim.fn.setreg("+", table.concat(lines, "\n"))
  vim.notify(("Copied %d diagnostics to clipboard"):format(#items))
end

-- Diagnostic keymaps are intentionally global, not LSP-scoped: conform and
-- nvim-lint publish diagnostics through vim.diagnostic without an LSP client.
local map = vim.keymap.set

map("n", "<leader>e", diagnostic.open_float, { desc = "Line diagnostics" })
map("n", "<leader>xl", diagnostic.open_float, { desc = "Line diagnostics" })

map("n", "<leader>xb", function()
  require("telescope.builtin").diagnostics({ bufnr = 0 })
end, { desc = "Buffer diagnostics" })

map("n", "<leader>xc", copy_buffer_diagnostics, { desc = "Copy buffer diagnostics" })

map("n", "]d", function()
  diagnostic.jump({ count = 1 })
end, { desc = "Next diagnostic" })

map("n", "[d", function()
  diagnostic.jump({ count = -1 })
end, { desc = "Previous diagnostic" })

map("n", "]e", function()
  diagnostic.jump({ count = 1, severity = severity.ERROR })
end, { desc = "Next error" })

map("n", "[e", function()
  diagnostic.jump({ count = -1, severity = severity.ERROR })
end, { desc = "Previous error" })
