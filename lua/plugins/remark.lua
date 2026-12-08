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
    { "<leader>rx", "<cmd>RemarkDelete<cr>", desc = "Delete comment" },
    { "<leader>rX", "<cmd>RemarkClear<cr>", desc = "Clear all comments" },
    {
      "<leader>rw",
      function()
        local ui = require("remark.ui")
        local review = ui.review()

        if #review.comments == 0 then
          return ui.notify("no remarks yet", vim.log.levels.WARN)
        end

        local default = vim.fs.joinpath(vim.fn.getcwd(), "review.md")

        vim.ui.input({ prompt = "Export remarks to: ", default = default, completion = "file" }, function(path)
          if not path or path == "" then
            return
          end

          local lines = require("remark.exporters.text").lines(review)
          local ok, err = pcall(vim.fn.writefile, lines, vim.fn.expand(path))

          if ok then
            ui.notify(string.format("wrote %d remark(s) to %s", #review.comments, path))
          else
            ui.notify("export failed: " .. tostring(err), vim.log.levels.ERROR)
          end
        end)
      end,
      desc = "Export to file",
    },
  },
  opts = {},
}
