local M = {}

function M.setup()
  local dap = require("dap")

  require("config.dap.ui").setup()
  require("config.dap.javascript").setup()
  require("config.dap.dotnet").setup()
  require("config.dap.go").setup()
  require("config.dap.c").setup()

  -- Normalize string arguments from launch.json for every configuration.
  local convert = require("config.dap.utils").convert_arg_string_to_array

  for key in pairs(dap.configurations) do
    dap.listeners.on_config[key] = convert
  end

  require("config.dap.ui").setup_listeners()
end

return M
