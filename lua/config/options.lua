local opt = vim.opt

-- ============================================================================
-- Leader keys (must be set before lazy.nvim loads plugins)
-- ============================================================================

vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- ============================================================================
-- Files & persistence
-- ============================================================================

opt.fileformats = { "unix", "dos" }
opt.fileencoding = "utf-8"
opt.backup = false
opt.writebackup = false

-- Persistent undo.
opt.undofile = true
local undodir = vim.fs.joinpath(vim.fn.stdpath("state"), "undo")
vim.fn.mkdir(undodir, "p")
opt.undodir = undodir

-- Marks, registers, command/search history and v:oldfiles (which powers
-- "recent files" in Telescope and the dashboard).
opt.shada = "!,'100,<50,s10,h,/100"

-- ============================================================================
-- Indentation
-- 2 spaces globally. Neovim's built-in .editorconfig support overrides this
-- per project, so project conventions still win.
-- ============================================================================

opt.expandtab = true
opt.tabstop = 2
opt.softtabstop = 2
opt.shiftwidth = 2
opt.shiftround = true
opt.autoindent = true
opt.smartindent = true

-- ============================================================================
-- UI
-- ============================================================================

opt.number = true
opt.relativenumber = true
opt.signcolumn = "yes:2"
opt.wrap = false
opt.scrolloff = 8
opt.sidescrolloff = 8

-- 0.13: allow scrolloff to keep the cursor centered at the end of the file.
if vim.fn.exists("+scrolloffpad") == 1 then
  opt.scrolloffpad = 1
end
opt.splitright = true
opt.splitbelow = true
opt.splitkeep = "screen"
opt.winborder = "rounded"
opt.pumheight = 12
opt.laststatus = 3
opt.showmode = false
opt.termguicolors = true

-- Folds: available everywhere, opened by default. Treesitter supplies the
-- fold expression per buffer (see lua/plugins/treesitter.lua).
opt.foldlevelstart = 99
opt.foldlevel = 99

-- ============================================================================
-- Messages
-- Keep `hit-enter` so non-ui2 sessions (headless, 0.12) never auto-dismiss
-- `:messages` after a short timer. On 0.13+, enable built-in `ui2`, which
-- eliminates "Press ENTER" prompts and opens `:messages` in a scrollable
-- pager buffer (`q` to close; `<CR>` or `g<` expands collapsed output).
-- ============================================================================

opt.messagesopt = "hit-enter,history:1000,progress:c"

if vim.fn.has("nvim-0.13") == 1 then
  opt.messagesopt:append({ "maxheight:50", "pager:<CR>", "timeout:4000" })

  local ok, ui2 = pcall(require, "vim._core.ui2")
  if ok then
    local function enable_ui2()
      ui2.enable()
    end

    if #vim.api.nvim_list_uis() > 0 then
      enable_ui2()
    else
      vim.api.nvim_create_autocmd("UIEnter", {
        group = vim.api.nvim_create_augroup("UserUi2Enable", { clear = true }),
        once = true,
        callback = enable_ui2,
      })
    end
  end
end

opt.shortmess:append("cC")

-- ============================================================================
-- Search & replace
-- ============================================================================

opt.incsearch = true
opt.hlsearch = true
opt.ignorecase = true
opt.smartcase = true
opt.inccommand = "split"

-- ============================================================================
-- Editing
-- ============================================================================

opt.completeopt = { "menuone", "noselect" }
opt.confirm = true
opt.mouse = "a"
opt.jumpoptions = "stack"
opt.virtualedit = "block"

-- 0.13 applies virtual_lines.current_line on CursorHold. Keep diagnostics
-- responsive while keeping idle work modest.
opt.updatetime = 500

-- ============================================================================
-- Unused remote providers (silences :checkhealth noise)
-- ============================================================================

vim.g.loaded_ruby_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_node_provider = 0
vim.g.loaded_python3_provider = 0

-- ============================================================================
-- Shell (Windows / PowerShell)
--
-- Only use pwsh when it resolves to a normal executable (MSI, portable ZIP,
-- Scoop, Chocolatey), and fall back to Windows PowerShell otherwise. The
-- Microsoft Store build is an MSIX package whose app execution alias libuv
-- cannot stat, so vim.fn.executable("pwsh") returns 0 -- and launching it can
-- fail with ERROR_ACCESS_DENIED (0x80070005), breaking :!, :%!, :make and
-- anything else that goes through 'shell'.
-- ============================================================================

local has_pwsh = vim.fn.executable("pwsh") == 1

-- PowerShell 7 styles errors/warnings with ANSI escapes and formats output as
-- objects; strip both so :! output stays plain text. $PSStyle does not exist in
-- Windows PowerShell 5.1, so it is only added when pwsh is in use.
local pwsh_preamble = "$PSStyle.Formatting.Error = '';$PSStyle.Formatting.ErrorAccent = '';"
  .. "$PSStyle.Formatting.Warning = '';$PSStyle.OutputRendering = 'PlainText';"

opt.shell = has_pwsh and "pwsh" or "powershell"
opt.shellcmdflag = "-NoLogo -NoProfile -ExecutionPolicy RemoteSigned -Command "
  .. "[Console]::InputEncoding=[Console]::OutputEncoding=[System.Text.Encoding]::UTF8;"
  .. (has_pwsh and pwsh_preamble or "")
opt.shellredir = "2>&1 | Out-File -Encoding utf8 %s; exit $LastExitCode"
opt.shellpipe = "2>&1 | Out-File -Encoding utf8 %s; exit $LastExitCode"
opt.shellquote = ""
opt.shellxquote = ""

-- ============================================================================
-- Filetypes
-- .props/.targets are MSBuild XML (Directory.Build.props and friends).
-- ============================================================================

vim.filetype.add({
  extension = {
    props = "xml",
    targets = "xml",
    axaml = "xml",
    xaml = "xml",
    csproj = "xml",
    slnx = "xml",
    gohtml = "gotmpl",
    gotmpl = "gotmpl",
    ejs = "ejs",
  },
  -- Compose files otherwise resolve to plain `yaml`, so
  -- docker_compose_language_service would never attach.
  pattern = {
    ["docker%-compose.*%.ya?ml"] = "yaml.docker-compose",
    ["compose%.ya?ml"] = "yaml.docker-compose",
  },
})
