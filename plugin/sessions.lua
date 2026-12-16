local rootpath = util.datapath('sessions')
local options = { 'buffers', 'curdir', 'folds', 'tabpages', 'winsize', 'skiprtp' } -- sessionoptions used for saving

---init
vim.fn.mkdir(rootpath, 'p')

local function session()
  local name = vim.fn.getcwd():gsub('[/\\:]', '%%')
  local path = vim.fs.joinpath(rootpath, name .. '.vim')
  return vim.fn.fnameescape(vim.fs.normalize(path))
end

map.n('<Leader>ls', function()
  vim.cmd('silent! source ' .. session())

  vim.notify('Load session!!!')
end)

vim.api.nvim_create_user_command('SaveSession', function()
  local tmp = vim.o.sessionoptions
  vim.o.sessionoptions = table.concat(options, ',')
  vim.cmd('mksession! ' .. session())
  vim.o.sessionoptions = tmp

  vim.notify('Save session!!!')
end, {})
