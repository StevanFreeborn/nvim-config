# Nvim Config

My Neovim configuration. It is - as with all of us - a work in progress.

If you are curious about getting started with Neovim, I couldn't recommend this course from Typecraft enough: [Neovim for Newbs](https://typecraft.dev/neovim-for-newbs)

## Layout

```
init.lua                    entry point (thin)
lua/config/options.lua      options, leader keys, filetypes, shell
lua/config/lazy.lua         lazy.nvim bootstrap + setup
lua/config/diagnostics.lua  vim.diagnostic config + diagnostic keymaps
lua/config/autocmds.lua     LspAttach keymaps, misc autocmds
lua/config/keymaps.lua      global keymaps
lua/config/dap/*.lua        debugger UI, adapters, and launch configurations
lua/lsp/init.lua            vim.lsp.config("*") + the enabled server list
lua/lsp/servers.lua         per-server overrides
lua/lsp/util.lua            project detection helpers
lua/plugins/*.lua           lazy.nvim plugin specs
after/ftplugin/             per-filetype settings (e.g. Go tabs)
```

## Requirements

| Tool                           | Why                                                                 |
| ------------------------------ | ------------------------------------------------------------------- |
| Neovim 0.13+                   | `vim.lsp.config`, multicursor, `vim.hl.hl_op`, conceal-aware `wrap` |
| `git`, `rg`, `fd`              | lazy.nvim, Telescope                                                |
| `tree-sitter` CLI              | `:TSInstall` compiles parsers from source                           |
| 7-Zip, unzip, gzip, wget       | Mason package extraction and downloads                              |
| `pwsh` (PowerShell 7)          | configured as `shell` when available; falls back to `powershell`    |
| node, python, go, rust, dotnet | language servers / tooling                                          |
| Ollama + `qwen2.5-coder:7b`    | manual AI completion via Minuet (`<A-y>`)                           |
| Ollama + `qwen3.5:4b`          | CodeCompanion inline selection editing                              |
| Antigravity CLI (`agy`)        | default CodeCompanion chat agent                                    |
| OpenCode CLI (`opencode`)      | alternate CodeCompanion chat agent                                  |

`tree-sitter` and the winget packages are managed by my [dotfiles](https://github.com/StevanFreeborn/dotfiles).

## Keymaps

Leader is `<space>`. Groups are registered with which-key:

| Prefix      | Group                                                                                                                |
| ----------- | -------------------------------------------------------------------------------------------------------------------- |
| `<leader>a` | AI chat (`ai` edit selection, `ac` toggle chat, `aa` add selection)                                                  |
| `<leader>f` | find (`ff` files, `fg` grep, `fr` recent, `fb` buffers, `fh` help, `fs` symbols)                                     |
| `<leader>c` | code (`ca` action, `cr` rename, `cs` document symbols, `cw` workspace symbols, `cf` format)                          |
| `<leader>t` | test (`tr` run, `tf` file, `td` debug, `tS` stop, `to`/`tO` output, `tC` clear, `tt` summary, `tm`/`tM` marked, `tw`/`tW` watch) |
| `<leader>d` | debug (`dt` breakpoint, `db`/`dB` list/clear, `dc` continue, `dr` repl, `dx` terminate)                              |
| `<leader>x` | diagnostics (`xl` line, `xb` buffer, `xc` copy)                                                                      |
| `<leader>u` | ui (`uw` wrap, `us` screenkey, `ur` restart Neovim)                                                                  |
| `<leader>m` | AI completion (`ma` toggle auto-complete)                                                                            |
| `<leader>g` | git (`gd` diff view, `gD` close, `gh` history, `gf` current file history)                                            |
| `<leader>r` | review (`rc` comment, `rf` file comment, `rd` copy review, `rv` view, `rl` list, `rx` delete, `rX` clear, `rw` export) |

Other: `<leader>e` line diagnostic, `<leader>lg` lazygit, `<leader>v` python venv, `<C-p>` find files, `<C-b>` explorer, `]d`/`[d` next/prev diagnostic, `]e`/`[e` next/prev error, `<A-y>` AI completion in insert mode, `<leader>ma` toggle AI auto-complete.

LSP navigation (buffer-local on `LspAttach`): `gd` definition, `gD` declaration, `gi` implementation, `gy` type definition, `gr` references, `K` hover.

## Notes

- **Treesitter** is on the `main` branch. Highlighting is enabled per buffer with `vim.treesitter.start()` and missing parsers are installed automatically after startup. Folds use the native `vim.treesitter.foldexpr()`.
- **Formatting** is `conform.nvim` (format on save + `<leader>cf`), falling back to LSP for filetypes without a dedicated formatter.
- **Indentation** is 2 spaces globally; `.editorconfig` overrides per project, and `ftplugin/go.lua` uses tabs because `gofmt` requires them.
- **Colorscheme** is machine-local: `lua/current-theme.lua` is gitignored and falls back to `lavender-dimmed`.
- **AI completion** is `minuet-ai.nvim` against `http://zephyrus.freeborn.cloud:11434` using `qwen2.5-coder:7b`. Press `<A-y>` in insert mode to invoke it manually. Auto is off by default; `<leader>ma` toggles it. When enabled, Minuet is a fallback source, queried only when LSP/snippet completion returns nothing. Surrounding code is sent to that server when invoked.
- **AI chat and editing** is `codecompanion.nvim`. `<leader>ai` edits a visual selection with Ollama's `qwen3.5:4b` and shows the result as a reviewable diff. `<leader>ac` toggles the floating chat, and `<leader>aa` adds a visual selection to it. Chat defaults to Antigravity over `agy acp`; press `ga` in a chat to switch to OpenCode or another adapter.
- **Markdown** in chat and regular Markdown buffers is rendered by `render-markdown.nvim`.
- **Neovim 0.13** adds multicursor (`Q`, `q=`, `zq`, `]C`, `gQ`, `Ctrl-L`) and `:restart`. The config keeps a 0.12 fallback for yank highlighting where the APIs differ.
- `:checkhealth` and `:Lazy` are the first stops when something is off.
