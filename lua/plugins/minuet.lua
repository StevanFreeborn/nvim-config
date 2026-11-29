return {
  "milanglacier/minuet-ai.nvim",
  dependencies = { "hrsh7th/nvim-cmp" },
  event = "InsertEnter",
  cmd = "Minuet",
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

      -- Manual only for now: <A-y> in insert mode.
      cmp = {
        enable_auto_complete = false,
      },

      provider_options = {
        openai_fim_compatible = {
          name = "Ollama",
          end_point = "http://zephyrus.freeborn.cloud:11434/v1/completions",
          model = "qwen2.5-coder:7b",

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
