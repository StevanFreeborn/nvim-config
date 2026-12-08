return {
  "folke/which-key.nvim",
  dependencies = { "echasnovski/mini.icons" },
  event = "VeryLazy",
  opts = {
    spec = {
      { "<leader>f", group = "find" },
      { "<leader>c", group = "code" },
      { "<leader>t", group = "test" },
      { "<leader>d", group = "debug" },
      { "<leader>x", group = "diagnostics" },
      { "<leader>u", group = "ui" },
      { "<leader>m", group = "AI" },
      { "<leader>g", group = "git" },
      { "<leader>r", group = "review" },
    },
  },
}
