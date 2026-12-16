local path = require('core.path')

util.autocmd({ 'BufWritePre' }, {
  pattern = { 'COMMIT_EDITMSG', 'MERGE_MSG', '*.tmp', '*.bak' },
  callback = function()
    vim.opt_local.undofile = false
  end,
})

util.autocmd({ 'BufWritePre' }, {
  pattern = '*',
  callback = function(args)
    if path.is_temp(vim.api.nvim_buf_get_name(args.buf)) then
      vim.opt_local.undofile = false
    end
  end,
})

util.autocmd({ 'BufRead', 'BufNewFile' }, {
  pattern = '*.conf',
  callback = function()
    vim.api.nvim_set_option_value('filetype', 'conf', { buf = 0 })
  end,
})

util.autocmd({ 'BufRead', 'BufNewFile' }, {
  pattern = '*.v',
  callback = function()
    vim.api.nvim_set_option_value('filetype', 'v', { buf = 0 })
  end,
})

util.autocmd({ 'BufRead', 'BufNewFile' }, {
  pattern = '*.li',
  callback = function()
    vim.api.nvim_set_option_value('filetype', 'little', { buf = 0 })
  end,
})

util.autocmd({ 'BufRead', 'BufNewFile' }, {
  pattern = '*.llw',
  callback = function()
    vim.api.nvim_set_option_value('filetype', 'lelwel', { buf = 0 })
  end,
})

util.autocmd({ 'TextYankPost' }, {
  pattern = '*',
  callback = function()
    vim.highlight.on_yank({ higroup = 'IncSearch', timeout = 400 })
  end,
})

-- disable default syntax in these file.
-- when file is larged ,load regex syntax
-- highlight will cause very slow
util.autocmd({ 'FileType' }, {
  pattern = { 'c', 'cpp', 'lua', 'go', 'rust', 'python', 'typescript', 'typescriptreact' },
  callback = function()
    vim.cmd('syntax off')
  end,
})

vim.defer_fn(function()
  if vim.fn.executable('fcitx-remote') == 1 then
    util.autocmd({ 'InsertLeave' }, {
      callback = function()
        os.execute('fcitx-remote -c')
      end,
    })

    util.autocmd({ 'InsertEnter' }, {
      callback = function()
        os.execute('fcitx-remote -c')
      end,
    })
  end
end, 1000)
