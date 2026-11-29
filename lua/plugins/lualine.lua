return {
  "nvim-lualine/lualine.nvim",
  config = function()
    require("lualine").setup({
      options = {
        -- Derive colours from the active colorscheme instead of a fixed theme.
        theme = "auto",
        globalstatus = true,
      },
      sections = {
        lualine_x = {
          {
            function()
              local count = vim.diagnostic.count and vim.diagnostic.count() or {}
              local parts = {}
              for _, severity in ipairs({ "ERROR", "WARN", "INFO", "HINT" }) do
                local n = count[vim.diagnostic.severity[severity]]
                if n and n > 0 then
                  parts[#parts + 1] = n
                end
              end
              return table.concat(parts, " ")
            end,
            color = { fg = "#e06c75" },
          },
          "encoding",
          "fileformat",
          "filetype",
        },
      },
    })
  end,
}
