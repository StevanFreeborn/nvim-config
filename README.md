# Nvim Config

My Neovim configuration. It is - as with all of us - a work in progress.

If you are curious about getting started with Neovim, I couldn't recommend this course from Typecraft enough: [Neovim for Newbs](https://typecraft.dev/neovim-for-newbs)

## Layout

```
init.lua                    entry point
lua/config/                 options, keymaps, diagnostics, and DAP
lua/lsp/                    LSP setup and server overrides
lua/plugins/                lazy.nvim plugin specs
after/ftplugin/             per-filetype overrides
```

Keymaps and plugin behavior are intentionally not duplicated here. Use which-key and the files above as the source of truth.

## Requirements

| Tool                           | Why                                        |
| ------------------------------ | ------------------------------------------ |
| Neovim 0.13+                   | Core configuration and editor features     |
| `git`, `rg`, `fd`              | Plugin management, search, and file finding |
| Language toolchains            | The LSP servers and formatters you enable  |
| Ollama, Antigravity, OpenCode  | Optional AI integrations                   |

Tooling and package installation are managed by my [dotfiles](https://github.com/StevanFreeborn/dotfiles).

## Usage

Leader is `<space>`. Press it to browse mappings with which-key. LSP mappings are buffer-local.

Use `:checkhealth`, `:Lazy`, and `:Mason` when something needs attention.

## Notes

- The active colorscheme is machine-local in `lua/current-theme.lua`, which is gitignored.
- `:restart` reloads Neovim while preserving the current session.
