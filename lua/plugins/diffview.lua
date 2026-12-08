return {
  "sindrets/diffview.nvim",
  cmd = {
    "DiffviewOpen",
    "DiffviewClose",
    "DiffviewToggleFiles",
    "DiffviewFocusFiles",
    "DiffviewRefresh",
    "DiffviewFileHistory",
  },
  keys = {
    { "<leader>gd", "<cmd>DiffviewOpen<cr>", desc = "Diff view" },
    { "<leader>gD", "<cmd>DiffviewClose<cr>", desc = "Close diff view" },
    { "<leader>gh", "<cmd>DiffviewFileHistory<cr>", desc = "File history" },
    { "<leader>gf", "<cmd>DiffviewFileHistory %<cr>", desc = "File history (current)" },
  },
  opts = {},
}
