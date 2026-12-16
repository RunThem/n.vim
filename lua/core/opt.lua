local opt = vim.opt

--- directory
local cachepath = vim.fs.joinpath(vim.uv.os_homedir() or vim.env.HOME, '.cache', 'nvim')
for _, dir in ipairs({ 'swap', 'undo', 'backup', 'view', 'spell' }) do
  vim.fn.mkdir(vim.fs.joinpath(cachepath, dir), 'p')
end

opt.swapfile = false
opt.undofile = true
opt.directory = vim.fs.joinpath(cachepath, 'swap')
opt.undodir = vim.fs.joinpath(cachepath, 'undo')
opt.backupdir = vim.fs.joinpath(cachepath, 'backup')
opt.viewdir = vim.fs.joinpath(cachepath, 'view')
opt.spellfile = vim.fs.joinpath(cachepath, 'spell', 'en.utf-8.add')

--- encode
opt.fileencodings = 'utf-8,euc-cn,gb2312,gb18030,gbk,ucs-bom,cp936,latin1'

--- option
opt.viewoptions = 'folds,cursor,curdir,slash,unix'
opt.sessionoptions = 'curdir,help,tabpages,winsize'
opt.spelloptions = 'camel'
opt.virtualedit = 'all' -- fix gopls snippet
-- opt.clipboard = 'unnamedplus'
opt.ignorecase = true
opt.smartcase = true
opt.infercase = true
opt.timeoutlen = 500
opt.ttimeoutlen = 10
opt.updatetime = 100
opt.linebreak = true

opt.fillchars:append({ eob = ' ' })

--- ui
opt.termguicolors = true
opt.guicursor = 'a:ver1'
opt.completeopt = 'menu,menuone,noselect'
opt.shortmess = 'aoOTIcF'
opt.scrolloff = 7
opt.sidescrolloff = 5
opt.showtabline = 0
opt.winwidth = 30
opt.pumheight = 10
opt.laststatus = 3
opt.showmode = false
opt.list = true
-- opt.listchars = 'tab:»·,nbsp:+,trail:·,extends:→,precedes:←'
opt.listchars:append('tab: ·,nbsp: ,trail: ,extends: ,precedes: ,eol: ')
opt.breakindentopt = 'shift:2,min:20'
opt.showbreak = '↳  '
opt.foldlevelstart = 99
opt.foldmethod = 'expr'
opt.number = true
opt.signcolumn = 'yes'
opt.textwidth = 100
opt.colorcolumn = '100'
opt.concealcursor = 'nv'
opt.cursorline = true
-- opt.cursorcolumn = true

opt.smarttab = true
opt.expandtab = true
opt.tabstop = 2
opt.shiftwidth = 2

--- use rg in vim grep
opt.grepformat = '%f:%l:%c:%m,%f:%l:%m'
opt.grepprg = 'rg --vimgrep --no-heading --smart-case'

--- statuscolumn
vim.g.statuscol = function()
  return util.row() == vim.v.lnum and '   ' or '    '
end

opt.statuscolumn = '%l%#Function#%{%v:lua.vim.g.statuscol()%}%#'

--- Darwin option
if vim.uv.os_uname().sysname == 'Darwin' then
  vim.g.clipboard = {
    name = 'macOS-clipboard',
    copy = {
      ['+'] = 'pbcopy',
      ['*'] = 'pbcopy',
    },
    paste = {
      ['+'] = 'pbpaste',
      ['*'] = 'pbpaste',
    },
    cache_enabled = 0,
  }

  vim.g.python_host_prog = '/usr/bin/python'
  vim.g.python3_host_prog = '/usr/local/bin/python3'
end
