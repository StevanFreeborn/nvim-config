-- Prompt-based chat and in-buffer editing against the local Ollama server.
-- Minuet remains responsible for FIM autocomplete; CodeCompanion handles
-- visual-selection prompts, chat, and reviewed edits.
return {
  "olimorris/codecompanion.nvim",
  version = "^20.0.0",
  dependencies = {
    "nvim-lua/plenary.nvim",
  },
  cmd = {
    "CodeCompanion",
    "CodeCompanionChat",
    "CodeCompanionActions",
  },
  keys = {
    { "<leader>ai", ":CodeCompanion<CR>", mode = "v", desc = "AI edit selection" },
    { "<leader>ac", "<cmd>CodeCompanionChat Toggle<cr>", mode = "n", desc = "Toggle AI chat" },
    { "<leader>aa", "<cmd>CodeCompanionChat Add<cr>", mode = "v", desc = "Add selection to AI chat" },
  },
  opts = {
    display = {
      diff = {
        enabled = true,
      },
    },
    adapters = {
      http = {
        ollama = function()
          return require("codecompanion.adapters").extend("ollama", {
            env = {
              url = "http://zephyrus.freeborn.cloud:11434",
            },
            schema = {
              model = { default = "qwen3.5:4b" },
              num_ctx = { default = 8192 },
              think = { default = false },
              keep_alive = { default = "15m" },
              temperature = { default = 0.2 },
            },
          })
        end,
      },
    },
    interactions = {
      chat = {
        adapter = "ollama",
      },
      inline = {
        adapter = "ollama",
        opts = {
          -- Leave room for the prompt and reply within the 8K model context.
          max_context_tokens = 6000,
        },
      },
    },
  },
}
