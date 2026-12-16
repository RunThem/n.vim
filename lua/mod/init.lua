local path = require('core.path')

if vim.g.mod then
  local lazypath = path.datapath('lazy/lazy.nvim')
  if not vim.uv.fs_stat(lazypath) then
    vim.fn.mkdir(vim.fs.dirname(lazypath), 'p')
    local cmd = { 'git', 'clone', 'https://github.com/folke/lazy.nvim', lazypath }
    local res = vim.system(cmd, { text = true }):wait()
    if res.code ~= 0 then
      error(('failed to clone lazy.nvim: %s'):format(vim.trim(res.stderr or '')))
    end
  end

  vim.opt.runtimepath:prepend(lazypath)

  local plugins = require('mod.mods')

  require('lazy').setup(plugins, { lockfile = path.datapath('lazy-lock.json') })
end
