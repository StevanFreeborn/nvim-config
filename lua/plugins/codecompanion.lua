-- Chat defaults to Antigravity over ACP. Inline editing stays on the local
-- Ollama server, and OpenCode is available through its built-in ACP adapter.
-- Minuet remains responsible for FIM autocomplete.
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
      chat = {
        window = {
          layout = "float",
          width = 0.9,
          height = 0.9,
          border = "rounded",
          relative = "editor",
          opts = {
            breakindent = true,
            linebreak = true,
            wrap = true,
          },
        },
        intro_message = "Press ? for options",
        title = {
          text = {
            buffer = function(metadata)
              local adapter = metadata.adapter and metadata.adapter.formatted_name or "Chat"
              return metadata.title or adapter
            end,
          },
        },
      },
      diff = {
        enabled = true,
      },
    },
    adapters = {
      acp = {
        antigravity = function()
          local helpers = require("codecompanion.adapters.acp.helpers")

          return {
            name = "antigravity",
            formatted_name = "Antigravity",
            type = "acp",
            roles = {
              llm = "assistant",
              user = "user",
            },
            opts = {
              vision = true,
            },
            commands = {
              default = { "agy", "acp" },
            },
            defaults = {
              mcpServers = {},
              timeout = 20000,
            },
            parameters = {
              protocolVersion = 1,
              clientCapabilities = {
                fs = {
                  readTextFile = true,
                  writeTextFile = true,
                },
              },
              clientInfo = {
                name = "CodeCompanion.nvim",
                version = "1.0.0",
              },
            },
            handlers = {
              lifecycle = {
                setup = function()
                  return true
                end,
                auth = function()
                  return true
                end,
              },
              request = {
                build_messages = helpers.build_messages,
              },
            },
          }
        end,
      },
      http = {
        ollama = function()
          return require("codecompanion.adapters").extend("ollama", {
            env = {
              url = "http://zephyrus.freeborn.cloud:11434",
            },
            schema = {
              model = { default = "qwen3.5-32k" },
              num_ctx = { default = 16384 },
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
        adapter = "antigravity",
        roles = {
          llm = function(adapter)
            return adapter.formatted_name
          end,
          user = "Me",
        },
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
  config = function(_, opts)
    require("codecompanion").setup(opts)

    -- The active theme's muted DiffAdd/DiffDelete colors make inline review
    -- hard to read. Use darker line backgrounds and bright word-level marks.
    local function apply_diff_highlights()
      vim.api.nvim_set_hl(0, "CodeCompanionDiffAdd", { bg = "#10261A" })
      vim.api.nvim_set_hl(0, "CodeCompanionDiffDelete", { bg = "#2A1419" })
      vim.api.nvim_set_hl(0, "CodeCompanionDiffText", {
        bg = "#245C3C",
        fg = "#F2FFF5",
        bold = true,
      })
      vim.api.nvim_set_hl(0, "CodeCompanionDiffTextDelete", {
        bg = "#7E3039",
        fg = "#FFF1F2",
        bold = true,
      })
      vim.api.nvim_set_hl(0, "CodeCompanionDiffBanner", {
        bg = "#2E2A1E",
        fg = "#F5D38A",
        bold = true,
      })
      vim.api.nvim_set_hl(0, "CodeCompanionDiffBannerInline", {
        bg = "#2E2A1E",
        fg = "#F5D38A",
        bold = true,
      })
    end

    apply_diff_highlights()
    vim.api.nvim_create_autocmd("ColorScheme", {
      group = vim.api.nvim_create_augroup("UserCodeCompanionDiffHighlights", { clear = true }),
      callback = apply_diff_highlights,
    })

    -- Keep the temporary buffer name in line with the active agent.
    vim.api.nvim_create_autocmd("User", {
      group = vim.api.nvim_create_augroup("UserCodeCompanionChatName", { clear = true }),
      pattern = "CodeCompanionChatCreated",
      callback = function(ev)
        local bufnr = ev.data and ev.data.bufnr
        if not bufnr then
          return
        end

        local chat = require("codecompanion").buf_get_chat(bufnr)
        local adapter = chat and chat.adapter and chat.adapter.formatted_name or "Chat"
        pcall(vim.api.nvim_buf_set_name, bufnr, ("[%s] %d"):format(adapter, bufnr))
      end,
    })
  end,
}
