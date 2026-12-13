local M = {}

local function enter_launch_url()
  local co = coroutine.running()

  return coroutine.create(function()
    vim.ui.input({ prompt = "Enter URL: ", default = "http://localhost:" }, function(url)
      if url == nil or url == "" then
        return
      end

      coroutine.resume(co, url)
    end)
  end)
end

function M.setup()
  local dap = require("dap")
  local debug_server = vim.fs.joinpath(
    vim.fn.stdpath("data"),
    "mason",
    "packages",
    "js-debug-adapter",
    "js-debug",
    "src",
    "dapDebugServer.js"
  )

  for _, adapter_type in ipairs({ "node", "chrome", "msedge" }) do
    local pwa_type = "pwa-" .. adapter_type

    dap.adapters[pwa_type] = {
      type = "server",
      host = "localhost",
      port = "${port}",
      executable = {
        command = "node",
        args = { debug_server, "${port}" },
      },
    }

    dap.adapters[adapter_type] = function(callback, config)
      local native_adapter = dap.adapters[pwa_type]
      config.type = pwa_type

      if type(native_adapter) == "function" then
        native_adapter(callback, config)
      else
        callback(native_adapter)
      end
    end
  end

  for _, language in ipairs({ "typescript", "javascript", "typescriptreact", "javascriptreact", "vue" }) do
    dap.configurations[language] = {
      {
        type = "pwa-node",
        request = "launch",
        name = "Launch file using Node.js (nvim-dap)",
        program = "${file}",
        cwd = "${workspaceFolder}",
      },
      {
        type = "pwa-node",
        request = "attach",
        name = "Attach to process using Node.js (nvim-dap)",
        processId = require("dap.utils").pick_process,
        cwd = "${workspaceFolder}",
      },
      {
        type = "pwa-node",
        request = "launch",
        name = "Launch file using Node.js with ts-node/register (nvim-dap)",
        program = "${file}",
        cwd = "${workspaceFolder}",
        runtimeArgs = { "-r", "ts-node/register" },
      },
      {
        type = "pwa-chrome",
        request = "launch",
        name = "Launch Chrome (nvim-dap)",
        url = enter_launch_url,
        webRoot = "${workspaceFolder}",
        sourceMaps = true,
      },
      {
        type = "pwa-msedge",
        request = "launch",
        name = "Launch Edge (nvim-dap)",
        url = enter_launch_url,
        webRoot = "${workspaceFolder}",
        sourceMaps = true,
      },
    }
  end
end

return M
