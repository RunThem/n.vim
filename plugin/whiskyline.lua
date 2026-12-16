local path = require('core.path')
local api = vim.api

local whk = { bg = '#202328' }
local SEV = { 'Error', 'Warn', 'Info' }
local mode_colors = {
  ['n'] = '#ec5f67',
  ['no'] = '#51afef',
  ['v'] = '#51afef',
  ['V'] = '#51afef',
  ['i'] = '#98be65',
  ['\x16'] = '#51afef',
}

local function stl_attr(group)
  local color = api.nvim_get_hl(0, { name = group })
  return { fg = color.fg }
end

local function stl_fmt(name, val)
  return '%#Whisky' .. name .. '#' .. val .. '%*'
end

local function stl_hl(name, attr)
  if name ~= 'sk' then
    attr = vim.tbl_extend('force', {}, attr, { bg = whk.bg })
  end

  api.nvim_set_hl(0, 'Whisky' .. name, attr)
end

local function format_size(size)
  if size == 0 or size == -1 or size == -2 then
    return ''
  elseif size < 1024 then
    return string.format('%db ', size)
  elseif size < 1024 * 1024 then
    return string.format('%.1fk ', size / 1024)
  elseif size < 1024 * 1024 * 1024 then
    return string.format('%.1fm ', size / 1024 / 1024)
  end

  return string.format('%.1fg ', size / 1024 / 1024 / 1024)
end

local function format_diag_counts(counts)
  local cells = {}

  for i = 1, #SEV do
    local count = counts[i] or 0

    if count > 99 then
      cells[i] = '99'
    elseif count > 0 then
      cells[i] = string.format('%2d', count)
    else
      cells[i] = '  '
    end
  end

  return cells
end

local function file_label(name)
  local label = path.tail(name)
  if #label == 0 then
    label = 'UNKNOWN'
  end

  return label .. '%m'
end

local function mode_color(mode)
  return mode_colors[mode] or '#ec5f67'
end

local function format_lsp_progress(val)
  local msg = '    '

  if val.percentage then
    msg = val.percentage .. '%'

    if val.percentage < 10 then
      msg = msg .. '  '
    elseif val.percentage < 100 then
      msg = msg .. ' '
    end
  end

  if val.kind == 'end' then
    msg = '   '
  end

  return msg
end

local sep = {
  name = 'sep',
  text = ' ',
  hl = { bg = 'NONE', fg = 'NONE' },
}

local sk = {
  name = 'sk',
  text = ' ',
  hl = { bg = '#51afef', fg = 'NONE' },
}

local components = {
  sk,
  sep,

  sep,
  {
    name = 'mode',
    text = '',
    hl = function()
      return { fg = mode_color(api.nvim_get_mode().mode) }
    end,
    events = { 'ModeChanged', 'BufEnter' },
  },
  sep,

  sep,
  {
    name = 'Lsp',
    text = function(args)
      local msg = '    '
      if args.event == 'LspProgress' then
        msg = format_lsp_progress(args.data.params.value)
      end

      return '%.40{"' .. msg .. '"}'
    end,
    hl = 'Function',
    events = { 'LspProgress', 'LspAttach', 'LspDetach' },
  },
  sep,

  sep,
  {
    name = 'diag',
    text = function()
      local enabled = vim.diagnostic.is_enabled()
      local counts = {}

      for i = 1, #SEV do
        counts[i] = enabled and #vim.diagnostic.get(0, { severity = i }) or 0
      end

      local cells = format_diag_counts(counts)
      local parts = {}

      for i = 1, #SEV do
        -- 列间空格收进高亮组内, 否则会露出 StatusLine 默认背景
        local gap = i < #SEV and ' ' or ''
        parts[i] = '%#WhiskyDiag' .. SEV[i] .. '#' .. cells[i] .. gap .. '%*'
      end

      return table.concat(parts)
    end,
    hl = function()
      for i = 1, #SEV do
        stl_hl('Diag' .. SEV[i], stl_attr('DiagnosticSign' .. SEV[i]))
      end

      return { fg = 'NONE' }
    end,
    events = { 'DiagnosticChanged', 'BufEnter' },
  },
  sep,

  sep,
  {
    name = 'filesize',
    text = function()
      return format_size(vim.fn.getfsize(api.nvim_buf_get_name(0)))
    end,
    hl = 'Comment',
    events = { 'BufEnter' },
  },
  {
    name = 'fileinfo',
    text = function()
      return file_label(api.nvim_buf_get_name(0))
    end,
    hl = { fg = 'NONE' },
    events = { 'BufEnter' },
  },
  sep,

  {
    name = 'pad',
    text = '%=',
    hl = { bg = 'NONE', fg = 'NONE' },
  },

  sep,
  {
    name = 'linecol',
    text = '%-4.(%l:%c%) %P',
    hl = 'Label',
  },
  sep,

  sep,
  {
    name = 'filencode',
    text = '%{&fileencoding?&fileencoding:&encoding} %{&fileformat}',
    hl = 'Type',
  },
  sep,

  sep,
  sk,
}

local function apply_hl(comp)
  local attr = comp.hl

  if type(attr) == 'string' then
    attr = stl_attr(attr)
  elseif type(attr) == 'function' then
    attr = attr()
  end

  stl_hl(comp.name, attr)
end

local function apply_highlights()
  for _, comp in ipairs(components) do
    apply_hl(comp)
  end
end

local pieces = {}
local events = {}
local notified = {}

for idx, comp in ipairs(components) do
  pieces[idx] = type(comp.text) == 'string' and stl_fmt(comp.name, comp.text) or ''

  for _, event in ipairs(comp.events or {}) do
    events[event] = events[event] or {}
    table.insert(events[event], idx)
  end
end

local function refresh(idx, args)
  local comp = components[idx]
  local ok, err = pcall(function()
    if type(comp.text) == 'function' then
      pieces[idx] = stl_fmt(comp.name, comp.text(args))
    end

    if type(comp.hl) == 'function' then
      apply_hl(comp)
    end
  end)

  if ok then
    notified[comp.name] = nil
  elseif not notified[comp.name] then
    notified[comp.name] = true
    vim.notify('[Whisky] ' .. comp.name .. ' failed: ' .. tostring(err), vim.log.levels.ERROR)
  end
end

local function render(event, args)
  for _, idx in ipairs(events[event]) do
    refresh(idx, args)
  end

  vim.opt.stl = table.concat(pieces)
end

apply_highlights()
vim.opt.stl = table.concat(pieces)

for event in pairs(events) do
  util.autocmd(event, {
    callback = function(args)
      vim.schedule(function()
        render(args.event, args)
      end)
    end,
  })
end

util.autocmd('ColorScheme', {
  callback = function()
    apply_highlights()
    vim.cmd('redrawstatus')
  end,
})
