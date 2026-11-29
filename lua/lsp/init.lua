-- Modern LSP bootstrap: vim.lsp.config() + vim.lsp.enable() (0.11+).
--
-- This module owns:
--   * settings shared by every client (capabilities, message handlers)
--   * the list of servers to enable
--
-- Per-server tweaks live in lua/lsp/servers.lua.
local M = {}

-- nvim-lspconfig provides the runtime defaults for each of these names.
-- mason-lspconfig (automatic_enable = false) installs any that are missing.
local servers = {
  "clangd",
  "cssls",
  "docker_compose_language_service",
  "dockerls",
  "emmet_language_server",
  "eslint",
  "fsautocomplete",
  "gh_actions_ls",
  "gopls",
  "html",
  "jsonls",
  "lemminx",
  "lua_ls",
  "powershell_es",
  "pyright",
  "roslyn_ls",
  "rust_analyzer",
  "sqls",
  "tailwindcss",
  "ts_ls",
  "tsc",
  "vue_ls",
}

local level_by_message_type = {
  [1] = vim.log.levels.ERROR,
  [2] = vim.log.levels.WARN,
  [3] = vim.log.levels.INFO,
  [4] = vim.log.levels.DEBUG,
}

function M.setup()
  vim.lsp.config("*", {
    capabilities = require("cmp_nvim_lsp").default_capabilities(),
    handlers = {
      -- Route server messages to vim.notify. `result.type` is a number
      -- (MessageType 1..4); the previous string-keyed table always missed.
      ["window/showMessage"] = function(_, result, ctx)
        local client = vim.lsp.get_client_by_id(ctx.client_id)
        local level = level_by_message_type[result.type] or vim.log.levels.INFO

        vim.notify(result.message, level, {
          title = ("LSP[%s]"):format(client and client.name or "unknown"),
        })
      end,
    },
    -- `$/progress` is deliberately NOT overridden: the default handler feeds
    -- `client.progress`, which drives vim.lsp.status() and the statusline.
  })

  require("lsp.servers").setup()

  vim.lsp.enable(servers)
end

return M
