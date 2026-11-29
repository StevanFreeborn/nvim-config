return {
  "d7omdev/nuget.nvim",
  cmd = { "NuGetInstall", "NuGetRemove", "NuGetClearCache" },
  ft = "cs",
  dependencies = { "nvim-telescope/telescope.nvim" },
  config = function()
    require("nuget").setup()
  end,
}
