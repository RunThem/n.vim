local path = require('core.path')
local fn = vim.fn

vim.diagnostic.config({
  signs = {
    numhl = {
      [vim.diagnostic.severity.ERROR] = 'DiagnosticSignError',
      [vim.diagnostic.severity.WARN] = 'DiagnosticSignWarn',
      [vim.diagnostic.severity.INFO] = 'DiagnosticSignInfo',
      [vim.diagnostic.severity.HINT] = 'DiagnosticSignHint',
    },
  },
  update_in_insert = false,
  underline = true,
  severity_sort = true,
  -- virtual_text = true,
  -- virtual_lines = true,
})

---@type string[]
local files = fn.glob(path.confpath('lsp/*.lua'), false, true)

local function executable(server)
  local cmd = vim.lsp.config[server].cmd
  if type(cmd) == 'function' then
    return true
  end
  local exe = type(cmd) == 'table' and cmd[1] or cmd
  return type(exe) == 'string' and fn.executable(exe) == 1
end

-- clice is a third C/C++ server that is deliberately kept off. ccls and clangd are both on and
-- split projects between them via their `root_dir` (see lsp/ccls.lua and lsp/clangd.lua).
-- Servers whose binary is not installed are skipped to avoid invalid-config errors.
for _, f in ipairs(files) do
  local server = fn.fnamemodify(f, ':t:r')
  if server ~= 'clice' and executable(server) then
    vim.lsp.enable(server)
  end
end
