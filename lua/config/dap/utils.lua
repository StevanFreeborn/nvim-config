local M = {}

--- Convert a string `args` value from launch.json into a list.
---@param config table
---@return table
function M.convert_arg_string_to_array(config)
  local converted = {}

  for key, value in pairs(vim.deepcopy(config)) do
    if key == "args" and type(value) == "string" then
      converted[key] = require("dap.utils").splitstr(value)
    else
      converted[key] = value
    end
  end

  return converted
end

return M
