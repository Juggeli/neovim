local cmd = vim.cmd
local fn = vim.fn
local opt = vim.o
local g = vim.g

g.mapleader = ' '
g.maplocalleader = ','

opt.compatible = false

-- Enable true colour support
if fn.has('termguicolors') then
  opt.termguicolors = true
end

-- See :h <option> to see what the options do

-- Search down into subfolders
opt.path = vim.o.path .. '**'

opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.showmatch = true -- Highlight matching parentheses, etc
opt.incsearch = true
opt.hlsearch = true

opt.spell = true
opt.spelllang = 'en'

opt.expandtab = true
opt.tabstop = 2
opt.softtabstop = 2
opt.shiftwidth = 2
opt.foldenable = true
opt.history = 2000
opt.nrformats = 'bin,hex' -- 'octal'
opt.undofile = true
opt.splitright = true
opt.splitbelow = true
opt.cmdheight = 0
opt.smartindent = true

opt.fillchars = [[eob: ,fold: ,foldopen:,foldsep: ,foldclose:]]

-- Preview substitutions live
opt.inccommand = 'split'

-- Set mouse scroll speed
opt.mousescroll = 'ver:1,hor:1'

-- Always show the signcolumn, otherwise it would shift the text each time
opt.signcolumn = 'yes'

-- Sync clipboard between OS and Neovim.
vim.opt.clipboard = 'unnamedplus'

-- Without a local display there is no clipboard tool, so yank through the terminal
-- with OSC 52. Herdr ignores OSC 52 reads and selections other than "c", so both
-- registers write to "c" and paste returns the last yank instead of querying.
local is_remote = vim.env.SSH_TTY or vim.env.SSH_CONNECTION
local is_headless = fn.has('linux') == 1 and not (vim.env.WAYLAND_DISPLAY or vim.env.DISPLAY)
if (is_remote or is_headless) and not vim.env.TMUX then
  local osc52_copy = require('vim.ui.clipboard.osc52').copy('+')
  local last_yank = { { '' }, 'v' }

  local function copy(lines, regtype)
    last_yank = { lines, regtype }
    osc52_copy(lines)
  end

  local function paste()
    return last_yank
  end

  g.clipboard = {
    name = 'OSC 52 (copy only)',
    copy = { ['+'] = copy, ['*'] = copy },
    paste = { ['+'] = paste, ['*'] = paste },
  }
end

-- Configure Neovim diagnostic messages
local function prefix_diagnostic(prefix, diagnostic)
  return string.format(prefix .. ' %s', diagnostic.message)
end

vim.diagnostic.config {
  virtual_text = {
    prefix = '',
    format = function(diagnostic)
      local severity = diagnostic.severity
      if severity == vim.diagnostic.severity.ERROR then
        return prefix_diagnostic('󰅚', diagnostic)
      end
      if severity == vim.diagnostic.severity.WARN then
        return prefix_diagnostic('⚠', diagnostic)
      end
      if severity == vim.diagnostic.severity.INFO then
        return prefix_diagnostic('ⓘ', diagnostic)
      end
      if severity == vim.diagnostic.severity.HINT then
        return prefix_diagnostic('󰌶', diagnostic)
      end
      return prefix_diagnostic('■', diagnostic)
    end,
  },
  signs = {
    text = {
      -- Requires Nerd fonts
      [vim.diagnostic.severity.ERROR] = '󰅚',
      [vim.diagnostic.severity.WARN] = '⚠',
      [vim.diagnostic.severity.INFO] = 'ⓘ',
      [vim.diagnostic.severity.HINT] = '󰌶',
    },
  },
  update_in_insert = false,
  underline = true,
  severity_sort = true,
  float = {
    focusable = false,
    style = 'minimal',
    border = 'rounded',
    source = 'if_many',
    header = '',
    prefix = '',
  },
}

g.editorconfig = true

-- Show indicator at 80 characters
vim.opt.colorcolumn = '80'

-- Native plugins
cmd.filetype('plugin', 'indent', 'on')
cmd.packadd('cfilter') -- Allows filtering the quickfix list with :cfdo

-- let sqlite.lua (which some plugins depend on) know where to find sqlite
vim.g.sqlite_clib_path = require('luv').os_getenv('LIBSQLITE')
