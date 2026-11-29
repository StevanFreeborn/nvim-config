local neotest = function()
  return require("neotest")
end

return {
  "nvim-neotest/neotest",
  dependencies = {
    "nvim-neotest/nvim-nio",
    "nvim-neotest/neotest-python",
    "nvim-neotest/neotest-jest",
    "marilari88/neotest-vitest",
    { "stevanfreeborn/neotest-playwright", branch = "fork" },
    "issafalcon/neotest-dotnet",
    "stevanfreeborn/neotest-go",
  },
  cmd = "Neotest",
  keys = {
    {
      "<leader>tr",
      function()
        neotest().run.run()
      end,
      desc = "Run nearest test",
    },
    {
      "<leader>tf",
      function()
        neotest().run.run(vim.fn.expand("%"))
      end,
      desc = "Run file tests",
    },
    {
      "<leader>td",
      function()
        neotest().run.run({ strategy = "dap" })
      end,
      desc = "Debug nearest test",
    },
    {
      "<leader>tS",
      function()
        neotest().run.stop()
      end,
      desc = "Stop test run",
    },
    {
      "<leader>to",
      function()
        neotest().output.open()
      end,
      desc = "Test output",
    },
    {
      "<leader>tO",
      function()
        neotest().output_panel.open()
      end,
      desc = "Test output panel",
    },
    {
      "<leader>tC",
      function()
        neotest().output_panel.clear()
      end,
      desc = "Clear test output",
    },
    {
      "<leader>tt",
      function()
        neotest().summary.open()
      end,
      desc = "Test summary",
    },
    {
      "<leader>tm",
      function()
        neotest().summary.run_marked()
      end,
      desc = "Run marked tests",
    },
    {
      "<leader>tM",
      function()
        neotest().summary.clear_marked()
      end,
      desc = "Clear marked tests",
    },
    {
      "<leader>tw",
      function()
        neotest().watch.watch()
      end,
      desc = "Watch tests",
    },
    {
      "<leader>tW",
      function()
        neotest().watch.stop()
      end,
      desc = "Stop watching tests",
    },
  },
  config = function()
    local neotest_ns = vim.api.nvim_create_namespace("neotest")

    vim.diagnostic.config({
      virtual_text = {
        format = function(diagnostic)
          local message = diagnostic.message:gsub("\n", " "):gsub("\t", " "):gsub("%s+", " "):gsub("^%s+", "")
          return message
        end,
      },
    }, neotest_ns)

    require("neotest").setup({
      log_level = vim.log.levels.WARN,
      summary = {
        follow = false,
      },
      adapters = {
        require("neotest-python"),
        require("neotest-jest"),
        require("neotest-vitest"),
        require("neotest-playwright").adapter({
          options = {
            persist_project_selection = true,
            enable_dynamic_test_discovery = true,
            preset = "headed",
            experimental = {
              telescope = {
                enabled = true,
              },
            },
            get_playwright_binary = function()
              return vim.uv.cwd() .. "/node_modules/.bin/playwright"
            end,
          },
        }),
        require("neotest-dotnet")({
          dap = {
            adapter_name = "coreclr",
          },
          discovery_root = "solution",
        }),
        require("neotest-go"),
      },
    })
  end,
}
