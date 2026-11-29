-- Formatting via conform.nvim. Linting stays with the language servers
-- (eslint, pyright, clangd, ...) so there is no separate linter plugin.
local format = function()
  require("conform").format({ async = true, lsp_format = "fallback" })
end

return {
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    keys = {
      { "<leader>gf", format, desc = "Format buffer" },
      { "<leader>cf", format, desc = "Format buffer" },
    },
    opts = {
      formatters_by_ft = {
        lua = { "stylua" },
        python = { "isort", "black" },
        javascript = { "prettier" },
        javascriptreact = { "prettier" },
        typescript = { "prettier" },
        typescriptreact = { "prettier" },
        vue = { "prettier" },
        css = { "prettier" },
        scss = { "prettier" },
        less = { "prettier" },
        html = { "prettier" },
        json = { "prettier" },
        jsonc = { "prettier" },
        yaml = { "prettier" },
        markdown = { "prettier" },
        c = { "clang_format" },
        cpp = { "clang_format" },
        go = { "gofmt" },
        rust = { "rustfmt" },
        fsharp = { "fantomas" },
        -- csharp: no standalone formatter installed; roslyn_ls formats via LSP fallback.
      },
      format_on_save = {
        timeout_ms = 500,
        lsp_format = "fallback",
      },
      default_format_opts = {
        lsp_format = "fallback",
      },
    },
  },
}
