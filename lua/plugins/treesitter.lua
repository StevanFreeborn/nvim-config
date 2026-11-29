-- Parsers this config expects. nvim-treesitter `main` dropped `ensure_installed`
-- and no longer enables highlighting on its own, so both are handled here.
local ensure_installed = {
  "bash",
  "c",
  "c_sharp",
  "css",
  "csv",
  "dockerfile",
  "editorconfig",
  "fsharp",
  "go",
  "html",
  "javascript",
  "jsdoc",
  "json",
  "lua",
  "markdown",
  "markdown_inline",
  "nginx",
  "proto",
  "python",
  "rust",
  "sql",
  "ssh_config",
  "toml",
  "tsx",
  "typescript",
  "vue",
  "xml",
  "yaml",
}

return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",
    lazy = false,
    config = function()
      -- `main` only accepts `install_dir` here; the old keys were silently
      -- ignored, which is why nothing was ever installed.
      require("nvim-treesitter.config").setup({})

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("UserTreesitter", { clear = true }),
        callback = function(ev)
          -- Highlighting is opt-in on `main`; no parser means no error.
          if not pcall(vim.treesitter.start, ev.buf) then
            return
          end

          -- Native fold expression (replaces nvim_treesitter#foldexpr()).
          vim.opt_local.foldmethod = "expr"
          vim.opt_local.foldexpr = "v:lua.vim.treesitter.foldexpr()"
          vim.opt_local.foldlevel = 99
        end,
      })

      -- `main` has no `auto_install` either; install the missing parsers once,
      -- after startup so the download never blocks the first paint.
      vim.api.nvim_create_autocmd("User", {
        pattern = "VeryLazy",
        once = true,
        callback = function()
          local config = require("nvim-treesitter.config")
          local installed = config.get_installed()
          local missing = vim.tbl_filter(function(lang)
            return not vim.tbl_contains(installed, lang)
          end, ensure_installed)

          if #missing > 0 then
            require("nvim-treesitter.install").install(missing, { summary = true })
          end
        end,
      })
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter-context",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      require("treesitter-context").setup()
    end,
  },
  {
    "hiphish/rainbow-delimiters.nvim",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      require("rainbow-delimiters.setup").setup()
    end,
  },
  {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      local highlight = {
        "RainbowRed",
        "RainbowYellow",
        "RainbowBlue",
        "RainbowOrange",
        "RainbowGreen",
        "RainbowViolet",
        "RainbowCyan",
      }

      local hooks = require("ibl.hooks")

      hooks.register(hooks.type.HIGHLIGHT_SETUP, function()
        vim.api.nvim_set_hl(0, "RainbowRed", { fg = "#E06C75" })
        vim.api.nvim_set_hl(0, "RainbowYellow", { fg = "#E5C07B" })
        vim.api.nvim_set_hl(0, "RainbowBlue", { fg = "#61AFEF" })
        vim.api.nvim_set_hl(0, "RainbowOrange", { fg = "#D19A66" })
        vim.api.nvim_set_hl(0, "RainbowGreen", { fg = "#98C379" })
        vim.api.nvim_set_hl(0, "RainbowViolet", { fg = "#C678DD" })
        vim.api.nvim_set_hl(0, "RainbowCyan", { fg = "#56B6C2" })
      end)

      vim.g.rainbow_delimiters = { highlight = highlight }

      require("ibl").setup({
        scope = { highlight = highlight },
        exclude = { filetypes = { "dashboard" } },
      })

      hooks.register(hooks.type.SCOPE_HIGHLIGHT, hooks.builtin.scope_highlight_from_extmark)
    end,
  },
}
