return {
  {
    "StevanFreeborn/lavender-dimmed.nvim",
    name = "lavender-dimmed",
    lazy = false,
    priority = 1000,
    config = function()
      require("lavender-dimmed").setup()
    end,
  },
}
