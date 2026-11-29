---True when a neo-tree sidebar is showing in the current tabpage.
---@return boolean
local function sidebar_visible()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "neo-tree" then
      return true
    end
  end

  return false
end

---Open the sidebar (following the current file) or close it if it is showing.
---
---`Neotree ... reveal` only ever opens: it leaves focus in the editor window, so
---neo-tree's own `q`/`close_window` mapping is out of reach and the usual way
---out is `:close`. Toggling from any window removes that trap.
local function toggle_sidebar()
  if sidebar_visible() then
    require("neo-tree").close_all()
  else
    vim.cmd("Neotree filesystem reveal right")
  end
end

return {
  "nvim-neo-tree/neo-tree.nvim",
  branch = "v3.x",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-tree/nvim-web-devicons",
    "MunifTanjim/nui.nvim",
  },
  cmd = { "Neotree" },
  keys = {
    { "<C-b>", toggle_sidebar, desc = "Toggle explorer" },
  },
  config = function()
    require("neo-tree").setup({
      -- Don't leave an empty tree behind when the last editor window closes.
      close_if_last_window = true,
      filesystem = {
        use_libuv_file_watcher = true,
        -- Keep the tree pointed at the buffer you are editing, so opening the
        -- sidebar does not require a separate "reveal" each time.
        follow_current_file = { enabled = true },
        filtered_items = {
          visible = true,
        },
      },
      window = {
        mappings = {
          ["Y"] = {
            function(state)
              local node = state.tree:get_node()
              local path = node:get_id()
              vim.fn.setreg("+", path, "c")
              vim.notify("Copied: " .. path .. " to clipboard")
            end,
            desc = "Copy path to clipboard",
          },
          ["O"] = {
            function(state)
              local node = state.tree:get_node()
              vim.notify("Opening: " .. node.path)

              local _, err = vim.ui.open(node.path)

              if err then
                vim.notify("Error opening explorer: " .. err, vim.log.levels.ERROR)
              end
            end,
            desc = "Open in default app",
          },
          ["P"] = { "toggle_preview", config = { use_float = false } },
        },
      },
      event_handlers = {
        {
          event = "file_open_requested",
          handler = function()
            vim.cmd("Neotree close")
          end,
        },
      },
    })
  end,
}
