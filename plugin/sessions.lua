local path = require('core.path')
local rootpath = path.datapath('sessions')
local options = { 'buffers', 'curdir', 'folds', 'tabpages', 'winsize', 'skiprtp' } -- sessionoptions used for saving

---init
vim.fn.mkdir(rootpath, 'p')

local function legacy_encode(cwd)
  return cwd:gsub('[/\\:]', '%%')
end

local function session_path(encode)
  local name = encode(vim.fn.getcwd())
  return vim.fs.normalize(vim.fs.joinpath(rootpath, name .. '.vim'))
end

local function source_session(file)
  vim.cmd('silent! source ' .. vim.fn.fnameescape(file))
end

map.n('<Leader>ls', function()
  local file = session_path(path.encode)
  if not vim.uv.fs_stat(file) then
    file = session_path(legacy_encode)
  end

  source_session(file)
  vim.notify('Load session!!!')
end)

vim.api.nvim_create_user_command('SaveSession', function()
  local tmp = vim.o.sessionoptions
  vim.o.sessionoptions = table.concat(options, ',')
  vim.cmd('mksession! ' .. vim.fn.fnameescape(session_path(path.encode)))
  vim.o.sessionoptions = tmp

  vim.notify('Save session!!!')
end, {})
