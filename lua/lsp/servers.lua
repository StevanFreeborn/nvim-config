-- Per-server overrides. nvim-lspconfig supplies the defaults; anything here is
-- merged on top of runtime/lsp/<name>.lua.
local util = require("lsp.util")

local M = {}

local TS_MARKERS = { "tsconfig.json", "jsconfig.json", "package.json", ".git" }

local vue_plugin_path = vim.fs.joinpath(
  vim.fn.stdpath("data"),
  "mason",
  "packages",
  "vue-language-server",
  "node_modules",
  "@vue",
  "language-server"
)

-- The Vue TypeScript plugin is only loaded when the language server is actually
-- installed; a dangling `location` makes ts_ls log errors on every start.
local ts_init_options = {}

if vim.uv.fs_stat(vue_plugin_path) then
  ts_init_options.plugins = {
    {
      name = "@vue/typescript-plugin",
      location = vue_plugin_path,
      languages = { "vue" },
      configNamespace = "typescript",
    },
  }
end

--- Project root for TypeScript/JavaScript buffers.
--- @param bufnr integer
--- @return string?
local function ts_root(bufnr)
  return vim.fs.root(bufnr, TS_MARKERS)
end

function M.setup()
  -- ==========================================================================
  -- ESLint
  -- The wrapper below is the pattern documented in nvim-lspconfig/lsp/eslint.lua.
  -- ==========================================================================

  local base_eslint_on_attach = vim.lsp.config.eslint.on_attach

  vim.lsp.config("eslint", {
    on_attach = function(client, bufnr)
      if base_eslint_on_attach then
        base_eslint_on_attach(client, bufnr)
      end

      vim.api.nvim_create_autocmd("BufWritePre", {
        buffer = bufnr,
        command = "LspEslintFixAll",
      })
    end,
  })

  -- ==========================================================================
  -- Roslyn (.NET)
  -- ==========================================================================

  vim.lsp.config("roslyn_ls", {
    settings = {
      ["csharp|projects"] = {
        dotnet_enable_file_based_programs = true,
      },
    },
    root_dir = function(bufnr, cb)
      local bufname = vim.api.nvim_buf_get_name(bufnr)

      -- Decompiled sources: reuse the previous buffer's client root.
      if bufname:find("[/\\]MetadataAsSource[/\\]") then
        local _, endpos = bufname:find("[/\\]MetadataAsSource[/\\]")

        if endpos and vim.fn.finddir(bufname:sub(1, endpos), vim.uv.os_tmpdir()) ~= "" then
          local prev = vim.fn.bufnr("#")
          local client = vim.lsp.get_clients({ name = "roslyn_ls", bufnr = (prev ~= -1 and prev) or nil })[1]

          if client then
            cb(client.config.root_dir)
            return
          end
        end
      end

      -- 1) .sln / .slnx
      local root = vim.fs.root(bufnr, function(fname)
        return fname:match("%.slnx?$") ~= nil
      end)

      -- 2) .csproj
      if not root then
        root = vim.fs.root(bufnr, function(fname)
          return fname:match("%.csproj$") ~= nil
        end)
      end

      -- 3) File-based app: the file's own directory.
      if not root then
        root = vim.uv.fs_realpath(vim.fs.dirname(bufname))
      end

      if root then
        cb(root)
      end
    end,
  })

  -- ==========================================================================
  -- TypeScript / JavaScript
  --
  -- ts_ls -> Vue projects (with the Vue TS plugin) and TypeScript < 7
  -- tsc   -> TypeScript >= 7 (the native compiler; `--lsp` only exists there)
  --
  -- Decided per buffer through root_dir, so opening a second project in the
  -- same session is handled too.
  -- ==========================================================================

  vim.lsp.config("ts_ls", {
    filetypes = { "typescript", "javascript", "javascriptreact", "typescriptreact", "vue" },
    init_options = ts_init_options,
    root_dir = function(bufnr, on_dir)
      local root = ts_root(bufnr)

      if not root then
        return
      end

      if util.is_vue_project(root) then
        on_dir(root)
        return
      end

      local major = util.ts_major(root)

      if not major or major < 7 then
        on_dir(root)
      end
    end,
  })

  -- `tsc` replaces the deprecated `tsgo` config. It resolves node_modules/.bin
  -- itself and only attaches when a binary supporting `--lsp` exists.
  local base_tsc_root_dir = vim.lsp.config.tsc.root_dir

  vim.lsp.config("tsc", {
    root_dir = function(bufnr, on_dir)
      local root = ts_root(bufnr)

      if not root then
        return
      end

      if util.is_vue_project(root) then
        return
      end

      if (util.ts_major(root) or 0) < 7 then
        return
      end

      if base_tsc_root_dir then
        base_tsc_root_dir(bufnr, on_dir)
      end
    end,
  })

  vim.lsp.config("vue_ls", {
    root_dir = function(bufnr, on_dir)
      local root = ts_root(bufnr)

      if root and util.is_vue_project(root) then
        on_dir(root)
      end
    end,
  })

  -- ==========================================================================
  -- JSON / schema support
  -- ==========================================================================

  vim.lsp.config("jsonls", {
    settings = {
      json = {
        schemas = require("schemastore").json.schemas(),
        validate = { enable = true },
        format = { enable = true },
      },
    },
  })

  -- ==========================================================================
  -- HTML / CSS / Emmet
  -- ==========================================================================

  vim.lsp.config("html", {
    filetypes = { "html", "ejs", "gotmpl" },
  })

  vim.lsp.config("emmet_language_server", {
    filetypes = { "html", "css", "javascriptreact", "typescriptreact", "vue", "gotmpl" },
  })

  vim.lsp.config("cssls", {
    filetypes = { "css", "scss", "less" },
  })

  -- tailwindcss ships a filetype list copied from tailwindcss-intellisense
  -- containing ~40 template filetypes Neovim does not define, which makes
  -- :checkhealth vim.lsp warn about "Unknown filetype". Keep only real ones.
  vim.lsp.config("tailwindcss", {
    filetypes = {
      "html",
      "css",
      "scss",
      "javascript",
      "javascriptreact",
      "typescript",
      "typescriptreact",
      "vue",
      "php",
      "blade",
      "xslt",
      "gotmpl",
      "ejs",
    },
  })

  -- ==========================================================================
  -- Docker
  -- ==========================================================================

  vim.lsp.config("dockerls", {})

  vim.lsp.config("docker_compose_language_service", {})

  -- ==========================================================================
  -- PowerShell
  --
  -- nvim-lspconfig builds the editor-services command with
  -- vim.fn.executable(shell). The Store build of PowerShell 7 is an MSIX app
  -- execution alias, which libuv cannot stat (and which can fail to launch
  -- with ERROR_ACCESS_DENIED), so prefer pwsh only when it resolves as a
  -- normal executable. See the shell notes in lua/config/options.lua.
  -- ==========================================================================

  vim.lsp.config("powershell_es", {
    bundle_path = vim.fs.joinpath(vim.fn.stdpath("data"), "mason", "packages", "powershell-editor-services"),
    shell = vim.fn.executable("pwsh") == 1 and "pwsh" or "powershell",
  })

  -- ==========================================================================
  -- C / C++
  --
  -- nvim-lspconfig's clangd defaults include `c.doxygen` and `cpp.doxygen`,
  -- which Neovim does not define. Keep only filetypes this config uses.
  -- ==========================================================================

  vim.lsp.config("clangd", {
    filetypes = { "c", "cpp", "objc", "objcpp", "cuda" },
  })

  -- ==========================================================================
  -- Go
  -- ==========================================================================

  vim.lsp.config("gopls", {
    filetypes = { "go", "gomod", "gowork", "gotmpl" },
    settings = {
      gopls = {
        buildFlags = { "-tags=integration" },
      },
    },
  })

  -- ==========================================================================
  -- Rust
  -- ==========================================================================

  vim.lsp.config("rust_analyzer", {
    settings = {
      ["rust-analyzer"] = {
        files = { watcher = "server" },
        check = { command = "clippy" },
        diagnostics = { enable = false },
      },
    },
  })

  -- ==========================================================================
  -- GitHub Actions (YAML)
  -- ==========================================================================

  vim.lsp.config("gh_actions_ls", {
    filetypes = { "yaml" },
    settings = {
      yaml = {
        schemas = {
          ["https://json.schemastore.org/github-workflow.json"] = "/*/.github/workflows/*",
        },
      },
    },
  })

  -- ==========================================================================
  -- SQL
  -- ==========================================================================

  vim.lsp.config("sqls", {
    filetypes = { "sql" },
  })

  -- lemminx ships an `xsl` filetype that Neovim never assigns (`.xsl` maps to
  -- `xslt`), which produced an "Unknown filetype" health warning.
  vim.lsp.config("lemminx", {
    filetypes = { "xml", "xsd", "xslt", "svg" },
  })

  -- lua_ls, pyright and fsautocomplete need no overrides; nvim-lspconfig's
  -- defaults are used as-is.
end

return M
