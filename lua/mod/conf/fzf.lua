return function()
  local fzf = require('fzf-lua')

  fzf.setup({
    fzf_bin = vim.fn.executable('sk') == 1 and 'sk' or 'fzf',
    winopts = {
      height = 0.3,
      width = 1,
      row = 1,
      col = 0.5,
      title = 'finder',
      preview = { hidden = 'hidden' },
    },
  })

  ---@keymap
  map.n('<Leader>ff', ':FzfLua files')
  map.n('<Leader>fa', ':FzfLua grep_project')
  map.n('<Leader>fw', ':FzfLua grep_cword')
  map.n('<Leader>fb', ':FzfLua grep_curbuf')
  map.n('<Leader>fs', ':FzfLua lsp_live_workspace_symbols')
  map.n('<Leader>fl', ':FzfLua resume')
end
