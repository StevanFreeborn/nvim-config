return {
  "milanglacier/minuet-ai.nvim",
  dependencies = { "hrsh7th/nvim-cmp" },
  event = "InsertEnter",
  cmd = "Minuet",
  keys = {
    {
      "<leader>ma",
      function()
        local config = require("minuet").config
        config.cmp.enable_auto_complete = not config.cmp.enable_auto_complete
        vim.notify(("Minuet auto-complete %s"):format(config.cmp.enable_auto_complete and "enabled" or "disabled"))
      end,
      desc = "Toggle AI auto-complete",
    },
  },
  config = function()
    require("minuet").setup({
      provider = "openai_fim_compatible",

      -- One FIM request per completion; the model returns a single suggestion.
      n_completions = 1,

      -- Characters, not tokens. Roughly 500 tokens for typical code.
      context_window = 2048,
      context_ratio = 0.75,

      -- These only apply once automatic completion is enabled.
      throttle = 2000,
      debounce = 600,

      -- Generous enough for a cold model load on the server.
      request_timeout = 8,
      notify = "warn",
      add_single_line_entry = true,

      -- Manual invocation is always available (<A-y>). Automatic completion is
      -- off by default and can be toggled with <leader>ma.
      cmp = {
        enable_auto_complete = false,
      },

      -- Only applies to automatic requests. Manual requests always run.
      enable_predicates = {
        function()
          return vim.bo.buftype == "" and not vim.bo.readonly and vim.bo.filetype ~= ""
        end,
      },

      provider_options = {
        openai_fim_compatible = {
          name = "Ollama",
          end_point = "http://zephyrus.freeborn.cloud:11434/v1/completions",
          model = "qwen2.5-coder-16k",

          -- Ollama ignores this value but Minuet requires a non-null key.
          api_key = function()
            return "ollama"
          end,

          stream = true,
          optional = {
            max_tokens = 64,
            top_p = 0.9,
            temperature = 0.2,
            -- Keep suggestions to the current block instead of inventing more.
            stop = { "\n\n" },
          },
        },
      },
    })
  end,
}
