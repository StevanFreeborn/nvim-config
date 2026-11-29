return {
  {
    "williamboman/mason.nvim",
    lazy = false,
    opts = {
      registries = {
        "github:mason-org/mason-registry",
        "github:Crashdummyy/mason-registry",
      },
    },
  },
  {
    "williamboman/mason-lspconfig.nvim",
    lazy = false,
    dependencies = { "williamboman/mason.nvim" },
    opts = {
      -- We call vim.lsp.enable() ourselves (see lua/lsp/init.lua).
      -- Note there is no `auto_install` in mason-lspconfig v2; missing servers
      -- are installed with :Mason (or via `ensure_installed`).
      automatic_enable = false,
    },
  },
  {
    "neovim/nvim-lspconfig",
    lazy = false,
    dependencies = {
      "williamboman/mason.nvim",
      "williamboman/mason-lspconfig.nvim",
      "b0o/SchemaStore.nvim",
      "hrsh7th/cmp-nvim-lsp",
    },
    config = function()
      require("lsp").setup()
    end,
  },
  {
    "linux-cultist/venv-selector.nvim",
    ft = "python",
    dependencies = {
      "neovim/nvim-lspconfig",
      "mfussenegger/nvim-dap",
      "mfussenegger/nvim-dap-python",
      { "nvim-telescope/telescope.nvim", tag = "v0.2.1" },
    },
    keys = {
      { "<leader>v", "<cmd>VenvSelect<cr>", desc = "Select Python venv" },
    },
    opts = {
      search = {},
      options = {},
    },
  },
}
