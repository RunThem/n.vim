local fs, fn = vim.fs, vim.fn

local sysname = vim.uv.os_uname().sysname

local windows = sysname == 'Windows_NT'
local macos = sysname == 'Darwin'
local linux = sysname == 'Linux'

local home = fs.normalize(vim.uv.os_homedir() or vim.env.HOME or '')
local confdir = fs.normalize(fn.stdpath('config'))
local datadir = fs.normalize(fn.stdpath('data'))
local cachedir = fs.joinpath(home, '.cache', 'nvim')

local tempdirs = { '/tmp' }
for _, name in ipairs({ 'TMPDIR', 'TEMP', 'TMP' }) do
  local dir = vim.env[name]

  if dir and dir ~= '' then
    tempdirs[#tempdirs + 1] = fs.normalize(dir)
  end
end

if macos then
  tempdirs[#tempdirs + 1] = '/private/tmp'
end

local function under(path, root)
  if not path or not root or path == '' or root == '' then
    return false
  end

  local child = fs.normalize(path)
  local parent = fs.normalize(root)
  if windows then
    child = child:lower()
    parent = parent:lower()
  end

  if child == parent then
    return true
  end
  if parent:sub(-1) ~= '/' then
    parent = parent .. '/'
  end

  return child:sub(1, #parent) == parent
end

local function tail(path, n)
  if not path or path == '' then
    return ''
  end

  local parts = vim.split(fs.normalize(path), '/', { trimempty = true })
  if #parts == 0 then
    return ''
  end

  n = n or 2
  local start = math.max(#parts - n + 1, 1)

  return table.concat(parts, '/', start, #parts)
end

local function is_temp(path)
  if not path or path == '' then
    return false
  end

  for _, dir in ipairs(tempdirs) do
    if under(path, dir) then
      return true
    end
  end

  return false
end

local function encode(path)
  if not path or path == '' then
    return ''
  end

  local normalized = fs.normalize(path)
  if windows then
    normalized = normalized:lower()
  end

  return (normalized:gsub('[^A-Za-z0-9._-]', function(char)
    return string.format('%%%02X', string.byte(char))
  end))
end

local function resolve(base, file)
  if not file or file == '' then
    return base
  end

  return fs.joinpath(base, file)
end

return {
  is_windows = function()
    return windows
  end,

  is_macos = function()
    return macos
  end,

  is_linux = function()
    return linux
  end,

  home = function()
    return home
  end,

  confpath = function(file)
    return resolve(confdir, file)
  end,

  datapath = function(file)
    return resolve(datadir, file)
  end,

  cachepath = function(file)
    return resolve(cachedir, file)
  end,

  under = under,
  tail = tail,
  is_temp = is_temp,
  encode = encode,
}
