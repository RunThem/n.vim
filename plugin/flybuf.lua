local api = vim.api

local path = require('core.path')
local winid = nil

local function fname_path(buf)
  local fname = api.nvim_buf_get_name(buf)
  if fname == '' then
    return '[No Name]'
  end

  return path.tail(fname)
end

local function build_entries(snapshot, hotkeys)
  local listed = {}

  for _, item in ipairs(snapshot) do
    if item.listed then
      listed[#listed + 1] = item
    end
  end

  table.sort(listed, function(a, b)
    return a.lastused > b.lastused
  end)

  local entries = {}
  for _, item in ipairs(listed) do
    local flag = item.current and '%' or (item.alternate and '#' or ' ')
    local entry = {
      bufnr = item.bufnr,
      flag = flag,
      name = item.name,
    }

    if flag == '#' or flag == '%' then
      local idx = ((entries[1] ~= nil and entries[1].flag == '%') and 2 or 1)
      table.insert(entries, idx, entry)
    else
      entries[#entries + 1] = entry
    end
  end

  local overflow = false
  for i, entry in ipairs(entries) do
    if i <= #hotkeys then
      entry.key = hotkeys:sub(i, i)
    else
      overflow = true
    end
  end

  return entries, overflow
end

local function layout_rows(entries)
  local rows = {}
  local width = 0

  for _, entry in ipairs(entries) do
    if #entry.name ~= 0 then
      local highlights = {}
      local prefix
      if entry.key then
        prefix = ' [' .. entry.key .. '] '
        highlights[#highlights + 1] = { 1, 2, 'Comment' }
        highlights[#highlights + 1] = { 2, 3, '@variable.builtin' }
        highlights[#highlights + 1] = { 3, 4, 'Comment' }
      else
        prefix = '     '
      end

      local name_range = { 5, #entry.name + 5 }
      highlights[#highlights + 1] = { name_range[1], name_range[2], 'Normal' }

      local text = prefix .. entry.name
      if #text > width then
        width = #text
      end

      rows[#rows + 1] = {
        bufnr = entry.bufnr,
        key = entry.key,
        text = text,
        highlights = highlights,
        name_range = name_range,
      }
    end
  end

  for _, row in ipairs(rows) do
    row.text = row.text .. (' '):rep(width - #row.text)
  end

  return rows, width
end

local function filter_rows(rows, bufnrs)
  local filtered = {}

  for _, row in ipairs(rows) do
    if not bufnrs[row.bufnr] then
      filtered[#filtered + 1] = row
    end
  end

  return filtered
end

local function toggle_selected(selected, bufnr)
  local next_selected = {}

  for key, value in pairs(selected) do
    next_selected[key] = value
  end

  if next_selected[bufnr] then
    next_selected[bufnr] = nil
  else
    next_selected[bufnr] = true
  end

  return next_selected
end

local function create_ns()
  local name = 'FlyBuf'

  local all = api.nvim_get_namespaces()
  if not all[name] then
    return api.nvim_create_namespace(name)
  end

  return all[name]
end

local function collect_snapshot()
  local current = vim.fn.bufnr('')
  local alternate = vim.fn.bufnr('#')
  local snapshot = {}

  for _, bufnr in ipairs(api.nvim_list_bufs()) do
    local info = vim.fn.getbufinfo(bufnr)[1]
    snapshot[#snapshot + 1] = {
      bufnr = bufnr,
      name = fname_path(bufnr),
      lastused = info and info.lastused or 0,
      listed = vim.bo[bufnr].buflisted,
      current = bufnr == current,
      alternate = bufnr == alternate,
    }
  end

  return snapshot
end

local function row_lines(rows)
  local lines = {}

  for i, row in ipairs(rows) do
    lines[i] = row.text
  end

  return lines
end

local function render_highlights(bufnr, ns, rows)
  for i, row in ipairs(rows) do
    for _, hl in ipairs(row.highlights) do
      api.nvim_buf_set_extmark(bufnr, ns, i - 1, hl[1], {
        hl_group = hl[3],
        end_col = hl[2],
      })
    end
  end
end

local function close_menu()
  if winid and api.nvim_win_is_valid(winid) then
    api.nvim_win_close(winid, true)
  end

  winid = nil
end

local function create_menu(opt)
  local entries, overflow = build_entries(collect_snapshot(), opt.hotkey)
  if #entries == 0 then
    return
  end

  if overflow then
    vim.notify('[FlyBuf] hotkey pool exhausted')
  end

  local rows, line_width = layout_rows(entries)
  if #rows == 0 then
    return
  end

  local ns = create_ns()
  local float_opt = {
    relative = 'editor',
    width = line_width < 40 and 40 or line_width,
    row = math.floor(vim.o.lines * 0.2),
    border = opt.border,
    style = 'minimal',
  }

  float_opt.col = math.floor(vim.o.columns * 0.5) - math.floor(float_opt.width * 0.5)

  local max_height = math.floor(vim.o.lines * 0.6)
  float_opt.height = #rows > max_height and max_height or #rows

  local bufnr = api.nvim_create_buf(false, false)
  vim.bo[bufnr].bufhidden = 'wipe'
  vim.bo[bufnr].buftype = 'nofile'

  local lwinid = api.nvim_open_win(bufnr, true, float_opt)
  api.nvim_win_set_hl_ns(lwinid, ns)
  api.nvim_set_option_value('winhl', 'Normal:Normal,FloatBorder:Constant', {
    scope = 'local',
    win = lwinid,
  })

  api.nvim_buf_set_lines(bufnr, 0, -1, false, row_lines(rows))
  vim.bo[bufnr].modifiable = false

  render_highlights(bufnr, ns, rows)

  local selected = {}
  local mark_extmarks = {}

  local function bind_shortcut(key, target)
    api.nvim_buf_set_keymap(bufnr, 'n', key, '', {
      noremap = true,
      nowait = true,
      callback = function()
        close_menu()
        api.nvim_win_set_buf(0, target)
      end,
    })
  end

  for _, row in ipairs(rows) do
    if row.key then
      bind_shortcut(row.key, row.bufnr)
    end
  end

  api.nvim_buf_set_keymap(bufnr, 'n', opt.mark, '', {
    noremap = true,
    nowait = true,
    callback = function()
      local index = api.nvim_win_get_cursor(lwinid)[1]
      local row = rows[index]
      if not row then
        return
      end

      selected = toggle_selected(selected, row.bufnr)

      if selected[row.bufnr] then
        local start_col, end_col = unpack(row.name_range)
        local id = api.nvim_buf_set_extmark(bufnr, ns, index - 1, start_col, {
          end_col = end_col,
          hl_group = 'Type',
        })

        mark_extmarks[row.bufnr] = id
      else
        local id = mark_extmarks[row.bufnr]
        if id then
          api.nvim_buf_del_extmark(bufnr, ns, id)
          mark_extmarks[row.bufnr] = nil
        end
      end
    end,
  })

  api.nvim_buf_set_keymap(bufnr, 'n', opt.delete, '', {
    noremap = true,
    nowait = true,
    callback = function()
      local targets = selected

      if next(targets) == nil then
        local index = api.nvim_win_get_cursor(lwinid)[1]
        local row = rows[index]
        if not row then
          return
        end
        targets = { [row.bufnr] = true }
      end

      for target in pairs(targets) do
        api.nvim_buf_delete(target, { force = true })
      end

      for _, row in ipairs(rows) do
        if targets[row.bufnr] and row.key then
          vim.keymap.del('n', row.key, { buffer = bufnr })
        end
      end

      rows = filter_rows(rows, targets)
      selected = {}
      mark_extmarks = {}

      vim.bo[bufnr].modifiable = true
      if #rows == 0 then
        close_menu()
        return
      end

      api.nvim_buf_clear_namespace(bufnr, ns, 0, -1)
      api.nvim_buf_set_lines(bufnr, 0, -1, false, row_lines(rows))

      vim.bo[bufnr].modifiable = false

      render_highlights(bufnr, ns, rows)

      api.nvim_win_set_config(lwinid, { height = #rows })
    end,
  })

  api.nvim_buf_set_keymap(bufnr, 'n', opt.quit, '', {
    noremap = true,
    nowait = true,
    callback = function()
      close_menu()
    end,
  })

  util.autocmd({ 'CursorMoved' }, {
    buffer = bufnr,
    callback = function()
      local pos = api.nvim_win_get_cursor(lwinid)
      api.nvim_win_set_cursor(lwinid, { pos[1], 2 })
    end,
  })

  util.autocmd({ 'BufDelete' }, {
    buffer = bufnr,
    callback = function()
      api.nvim_buf_clear_namespace(bufnr, ns, 0, -1)
    end,
  })

  return lwinid
end

map.n('gb', function()
  if winid and api.nvim_win_is_valid(winid) then
    close_menu()
    return
  end

  winid = create_menu({
    hotkey = 'asdfghwertyuiopzcvbnm',
    border = 'single',
    quit = 'q',
    mark = 'l',
    delete = 'x',
  })
end)
