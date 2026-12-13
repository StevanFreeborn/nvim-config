local M = {}

local function build_project()
  local default_path = vim.fn.getcwd() .. "/"

  if vim.g["dotnet_last_proj_path"] ~= nil then
    default_path = vim.g["dotnet_last_proj_path"]
  end

  local path = vim.fn.input("Path to your *proj file", default_path, "file")
  vim.g["dotnet_last_proj_path"] = path

  local cmd = { "dotnet", "build", "-c", "Debug", path }

  print("")
  print("Cmd to execute: " .. table.concat(cmd, " "))

  local result = vim.system(cmd, { text = true }):wait()

  if result.code == 0 then
    print("\nBuild: ✔️ ")
  else
    print("\nBuild: ❌ (code: " .. result.code .. ")")
  end
end

local function get_dll_path()
  local request = function()
    return vim.fn.input("Path to dll to debug: ", vim.fn.getcwd() .. "/bin/Debug/", "file")
  end

  if vim.g["dotnet_last_dll_path"] == nil then
    vim.g["dotnet_last_dll_path"] = request()
  elseif vim.fn.confirm("Change the path to dll?\n" .. vim.g["dotnet_last_dll_path"], "&yes\n&no", 2) == 1 then
    vim.g["dotnet_last_dll_path"] = request()
  end

  return vim.g["dotnet_last_dll_path"]
end

function M.setup()
  local dap = require("dap")

  dap.adapters.coreclr = {
    type = "executable",
    command = vim.fs.joinpath(
      vim.fn.stdpath("data"),
      "mason",
      "packages",
      "netcoredbg",
      "netcoredbg",
      "netcoredbg.exe"
    ),
    args = { "--interpreter=vscode" },
  }

  dap.configurations.cs = {
    {
      type = "coreclr",
      name = "Launch - coreclr (nvim-dap)",
      request = "launch",
      program = function()
        if vim.fn.confirm("Rebuild first?", "&yes\n&no", 2) == 1 then
          build_project()
        end

        return get_dll_path()
      end,
    },
  }
end

return M
