return {
  "NStefan002/screenkey.nvim",
  version = "*",
  cmd = "Screenkey",
  keys = {
    {
      "<leader>us",
      function()
        require("screenkey").toggle()
      end,
      desc = "Toggle screenkey",
    },
  },
}
