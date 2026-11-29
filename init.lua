-- Entry point. Keep this thin: everything lives under lua/config and lua/plugins.
--
-- Order matters:
--   1. options  -> leader keys must exist before lazy.nvim loads any plugin
--   2. lazy     -> bootstrap the plugin manager
--   3. the rest -> keymaps/autocmds may reference plugins, so they come after

require("config.options")
require("config.lazy")

require("config.diagnostics")
require("config.autocmds")
require("config.keymaps")

-- The active colorscheme is machine-local and gitignored (lua/current-theme.lua).
-- Fall back to the default when that file is absent, e.g. on a fresh clone.
local default_theme = "lavender-dimmed"

if not pcall(require, "current-theme") then
  pcall(vim.cmd.colorscheme, default_theme)
end

-- lavender-dimmed does not set g:colors_name itself, but lualine's "auto"
-- theme and several other plugins read it to pick matching colours.
if vim.g.colors_name == nil then
  vim.g.colors_name = default_theme
end
