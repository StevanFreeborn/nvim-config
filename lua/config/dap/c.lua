local M = {}

function M.setup()
  local dap = require("dap")

  dap.configurations.c = {
    {
      type = "lldb",
      name = "Launch",
      request = "launch",
      program = function()
        return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
      end,
      cwd = "${workspaceFolder}",
      stopOnEntry = false,
      args = {},
    },
    {
      type = "lldb",
      name = "Launch with arguments",
      request = "launch",
      program = function()
        return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
      end,
      cwd = "${workspaceFolder}",
      stopOnEntry = false,
      args = function()
        local args = vim.fn.input("Arguments: ")
        return require("dap.utils").splitstr(args)
      end,
    },
    {
      type = "lldb",
      name = "Attach to process",
      request = "attach",
      pid = require("dap.utils").pick_process,
      cwd = "${workspaceFolder}",
    },
  }

  local codelldb_path = vim.fn.has("win32") == 1
      and vim.fs.joinpath(
        vim.fn.stdpath("data"),
        "mason",
        "packages",
        "codelldb",
        "extension",
        "adapter",
        "codelldb.exe"
      )
    or vim.fs.joinpath(vim.fn.stdpath("data"), "mason", "packages", "codelldb", "extension", "adapter", "codelldb")

  dap.adapters.lldb = {
    type = "server",
    port = "${port}",
    executable = {
      command = codelldb_path,
      args = { "--port", "${port}" },
      detached = false,
    },
  }
end

return M
