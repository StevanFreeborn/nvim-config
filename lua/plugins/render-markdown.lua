-- Render CodeCompanion's Markdown chat buffers without affecting inline edits.
return {
  "MeanderingProgrammer/render-markdown.nvim",
  ft = {
    "markdown",
    "codecompanion",
    "codecompanion_chat_input",
  },
  dependencies = {
    "nvim-tree/nvim-web-devicons",
  },
  opts = {
    file_types = {
      "markdown",
      "codecompanion",
      "codecompanion_chat_input",
    },
  },
}
