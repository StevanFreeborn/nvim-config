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

-- `shadafile = "NONE"` used to disable all of this, which also emptied
-- `v:oldfiles` (breaking "recent files") and dropped marks/history.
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
opt.splitright = true
opt.splitbelow = true
opt.splitkeep = "screen"
opt.winborder = "rounded" -- 0.11+: rounded borders for every floating window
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
-- Dropping `hit-enter` removes "Press ENTER" prompts, but Neovim then requires
-- an explicit `wait:{ms}` to auto-dismiss long messages instead.
-- ============================================================================

opt.messagesopt = "history:1000,progress:c,wait:200"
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

-- ============================================================================
-- Unused remote providers (silences :checkhealth noise)
-- ============================================================================

vim.g.loaded_ruby_provider = 0
vim.g.loaded_perl_provider = 0

-- ============================================================================
-- Shell (Windows / PowerShell)
--
-- The Microsoft Store build of PowerShell 7 is an MSIX package whose app
-- execution alias lives in %LOCALAPPDATA%\Microsoft\WindowsApps. libuv cannot
-- stat that alias (so vim.fn.executable("pwsh") is 0), and spawning it can
-- fail outright with ERROR_ACCESS_DENIED (0x80070005) -- which also breaks
-- `:!`, `:%!`, `:make` and anything else going through 'shell'.
--
-- Only use pwsh when it resolves as a normal executable (MSI / Scoop /
-- Chocolatey), otherwise fall back to Windows PowerShell, which always exists.
-- ============================================================================

local has_pwsh = vim.fn.executable("pwsh") == 1

opt.shell = has_pwsh and "pwsh" or "powershell"
opt.shellcmdflag = "-NoLogo -NoProfile -ExecutionPolicy RemoteSigned -Command "
  .. "[Console]::InputEncoding=[Console]::OutputEncoding=[System.Text.Encoding]::UTF8;"
  .. (
    has_pwsh
      and ("$PSStyle.Formatting.Error = '';$PSStyle.Formatting.ErrorAccent = '';" .. "$PSStyle.Formatting.Warning = '';$PSStyle.OutputRendering = 'PlainText';")
    or ""
  )
opt.shellredir = "2>&1 | Out-File -Encoding utf8 %s; exit $LastExitCode"
opt.shellpipe = "2>&1 | Out-File -Encoding utf8 %s; exit $LastExitCode"
opt.shellquote = ""
opt.shellxquote = ""

-- ============================================================================
-- Filetypes
-- .props / .targets are MSBuild XML (Directory.Build.props, Directory.Packages.props).
-- ============================================================================

vim.filetype.add({
  extension = {
    props = "xml",
    targets = "xml",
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
