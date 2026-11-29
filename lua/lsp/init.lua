-- Modern LSP bootstrap: vim.lsp.config() + vim.lsp.enable() (0.11+).
--
-- This module owns:
--   * settings shared by every client (capabilities, message handlers)
--   * the list of servers to enable
--
-- Per-server tweaks live in lua/lsp/servers.lua.
local M = {}

-- nvim-lspconfig supplies the runtime defaults for each name. mason-lspconfig
-- does not install servers on its own, so anything missing comes from :Mason.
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

--- Servers to provision through mason-lspconfig's `ensure_installed`.
---
--- Two are excluded on purpose:
---   tsc       mason's `tsc` package is a deprecated TypeScript 2.x release,
---             while nvim-lspconfig's tsc config needs the TypeScript 7 native
---             compiler (it only attaches to a binary reporting version 7+).
---   roslyn_ls mason-lspconfig maps this to the `roslyn-language-server`
---             package, but the `roslyn` package already installed here ships
---             that same binary, so the two collide on the mason/bin shim.
local provision_excluded = { tsc = true, roslyn_ls = true }

M.ensure_installed = vim.tbl_filter(function(name)
  return not provision_excluded[name]
end, servers)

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
      -- `result.type` is numeric (MessageType 1..4).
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
