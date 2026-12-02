---Renders Markdown files with glow in terminal buffers that hold only the rendered output
---and re-render when their window's width or 'background' changes.
local M = {}

local function trim_terminal_exit_footer(buf)
  if not vim.api.nvim_buf_is_valid(buf) then
    return
  end
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  local last = #lines
  local function skip_blank_lines()
    while last > 0 and lines[last] == '' do
      last = last - 1
    end
  end
  skip_blank_lines()
  if last > 0 and lines[last]:match('^%[Process exited %d+%]$') then
    last = last - 1
  end
  skip_blank_lines()
  vim.bo[buf].modifiable = true
  vim.api.nvim_buf_set_lines(buf, last, -1, false, {})
  vim.bo[buf].modifiable = false
  vim.bo[buf].modified = false
end

local function close_preview()
  local preview = vim.b.glow_preview
  if preview.split then
    vim.cmd('close')
  elseif preview.return_buf and vim.api.nvim_buf_is_valid(preview.return_buf) then
    vim.api.nvim_win_set_buf(0, preview.return_buf)
  else
    vim.cmd('enew')
  end
end

local function new_preview_buffer()
  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].bufhidden = 'wipe'
  return buf
end

local function render(win, buf, preview)
  vim.api.nvim_win_set_buf(win, buf)
  local width = vim.api.nvim_win_get_width(win)
  vim.api.nvim_win_call(win, function()
    vim.fn.jobstart(
      { 'glow', '-s', vim.o.background, '-w', tostring(width - 2), preview.path },
      {
        term = true,
        on_exit = function()
          vim.schedule(function() trim_terminal_exit_footer(buf) end)
        end,
      }
    )
  end)
  vim.b[buf].glow_preview = vim.tbl_extend('force', preview, { width = width, background = vim.o.background })
  vim.keymap.set('n', 'q', close_preview, { buffer = buf })
end

local function is_regular_window(win)
  return win ~= 0 and vim.bo[vim.api.nvim_win_get_buf(win)].buftype == ''
end

local function window_for_buffer_preview()
  local current = vim.api.nvim_get_current_win()
  if is_regular_window(current) then
    return current
  end
  local previous = vim.fn.win_getid(vim.fn.winnr('#'))
  if is_regular_window(previous) then
    return previous
  end
  return nil
end

local function ensure_glow_available()
  if vim.fn.executable('glow') == 1 then
    return true
  end
  vim.notify('glow-preview: glow is not installed or not on $PATH', vim.log.levels.ERROR)
  return false
end

---Opens a preview of `path` in a full-height split on the far right. `q` closes the split.
---@param path string
function M.open_in_split(path)
  if not ensure_glow_available() then
    return
  end
  local buf = new_preview_buffer()
  local win = vim.api.nvim_open_win(buf, true, { split = 'right', win = -1 })
  render(win, buf, { path = path, split = true })
end

---Opens a preview of `path` as a new buffer, and `q` returns the window to the buffer it showed
---before. The preview replaces the current window's buffer when that is a regular buffer. From a
---special buffer such as a file browser, it goes to the previous window instead, and falls back
---to |glow-preview.open_in_split()| when that window is missing or special too.
---@param path string
function M.open(path)
  local win = window_for_buffer_preview()
  if not win then
    M.open_in_split(path)
    return
  end
  if not ensure_glow_available() then
    return
  end
  vim.api.nvim_set_current_win(win)
  render(win, new_preview_buffer(), { path = path, return_buf = vim.api.nvim_win_get_buf(win) })
end

local function is_outdated(win, preview)
  return preview.width ~= vim.api.nvim_win_get_width(win) or preview.background ~= vim.o.background
end

---Re-renders every preview among `windows` whose width or 'background' differs from its last
---render.
---@param windows integer[] window IDs, such as `v:event.windows` in a WinResized autocmd
function M.rerender_outdated(windows)
  for _, win in ipairs(windows) do
    if vim.api.nvim_win_is_valid(win) then
      local preview = vim.b[vim.api.nvim_win_get_buf(win)].glow_preview
      if preview and is_outdated(win, preview) then
        render(win, new_preview_buffer(), preview)
      end
    end
  end
end

return M
