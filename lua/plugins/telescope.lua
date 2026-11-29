return {
  {
    "nvim-telescope/telescope.nvim",
    tag = "v0.2.1",
    dependencies = { "nvim-lua/plenary.nvim" },
    keys = {
      { "<C-p>", "<cmd>Telescope find_files<cr>", desc = "Find files" },
      { "<leader>ff", "<cmd>Telescope find_files<cr>", desc = "Find files" },
      { "<leader>fg", "<cmd>Telescope live_grep<cr>", desc = "Find text" },
      { "<leader>fr", "<cmd>Telescope oldfiles<cr>", desc = "Recent files" },
      { "<leader>fb", "<cmd>Telescope buffers<cr>", desc = "Buffers" },
      { "<leader>fh", "<cmd>Telescope help_tags<cr>", desc = "Help tags" },
      { "<leader>fs", "<cmd>Telescope lsp_document_symbols<cr>", desc = "Document symbols" },
    },
    config = function()
      local actions = require("telescope.actions")
      local action_state = require("telescope.actions.state")

      -- Open the buffer picker; `dd` deletes the selected buffers and reopens.
      local buffer_searcher
      buffer_searcher = function()
        require("telescope.builtin").buffers({
          initial_mode = "normal",
          sort_mru = true,
          attach_mappings = function(prompt_buffer, map)
            local refresh = function()
              actions.close(prompt_buffer)
              vim.schedule(buffer_searcher)
            end

            map("n", "dd", function()
              local picker = action_state.get_current_picker(prompt_buffer)

              for _, entry in ipairs(picker:get_multi_selection()) do
                vim.api.nvim_buf_delete(entry.bufnr, { force = true })
              end

              refresh()
            end)

            return true
          end,
        })
      end

      vim.keymap.set("n", "<leader>fb", buffer_searcher, { desc = "Buffers" })
    end,
  },
  {
    "nvim-telescope/telescope-ui-select.nvim",
    dependencies = { "nvim-telescope/telescope.nvim" },
    config = function()
      require("telescope").setup({
        defaults = {
          path_display = function(_, path)
            local tail = require("telescope.utils").path_tail(path)
            return string.format("%s (%s)", tail, path)
          end,
        },
        extensions = {
          ["ui-select"] = {
            require("telescope.themes").get_dropdown({}),
          },
        },
      })

      require("telescope").load_extension("ui-select")
    end,
  },
  {
    "andrew-george/telescope-themes",
    dependencies = { "nvim-telescope/telescope.nvim" },
    cmd = "Telescope",
    config = function()
      require("telescope").load_extension("themes")
    end,
  },
}
