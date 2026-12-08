return {
  "smnatale/remark.nvim",
  cmd = {
    "RemarkComment",
    "RemarkComments",
    "RemarkEdit",
    "RemarkDelete",
    "RemarkDone",
    "RemarkView",
    "RemarkExport",
    "RemarkStart",
    "RemarkClear",
  },
  keys = {
    { "<leader>rc", "<cmd>RemarkComment<cr>", mode = { "n", "x" }, desc = "Add comment" },
    { "<leader>rf", "<cmd>RemarkComment!<cr>", desc = "File comment" },
    { "<leader>rd", "<cmd>RemarkDone<cr>", desc = "Copy review" },
    { "<leader>rv", "<cmd>RemarkView<cr>", desc = "View review" },
    { "<leader>rl", "<cmd>RemarkComments<cr>", desc = "List comments" },
  },
  opts = {},
}
