return function()
  local ft = require('guard.filetype')

  local function executable(cmd)
    return vim.fn.executable(cmd) == 1
  end

  local function fmt(filetype, config)
    if executable(config.cmd) then
      ft(filetype):fmt(config)
    end
  end

  local function lint(filetype, config)
    if executable(config.cmd) then
      ft(filetype):lint(config)
    end
  end

  fmt('c,cpp', {
    cmd = 'clang-format',
    stdin = true,
  })

  lint('c,cpp', {
    cmd = 'clang-tidy',
    args = { '--quiet', '-p', 'build' },
  })

  fmt('go', {
    cmd = 'golines',
    args = { '-m', '120' },
    stdin = true,
  })

  fmt('lua', {
    cmd = 'stylua',
    args = { '-' },
    stdin = true,
    find = '.stylua.toml',
  })

  fmt('rust', {
    cmd = 'rustfmt',
    stdin = true,
  })

  fmt('json', {
    cmd = 'json-fmt',
    stdin = true,
  })

  fmt('toml', {
    cmd = 'tombi',
    args = { 'format', '--offline', '-' },
    stdin = true,
  })

  vim.g.guard_config = { always_save = true }

  ---@keymap
  map.n('==', ':Guard fmt')
end
