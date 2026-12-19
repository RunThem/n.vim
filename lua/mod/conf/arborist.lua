return function()
  local arborist = require('arborist')

  arborist.setup({
    prefer_wasm = false,
    ignore = { 'latex' },
  })
end
