if vim.g.loaded_glow_preview then
  return
end
vim.g.loaded_glow_preview = true

local function regular_buffer_name(win)
  if win == 0 then
    return nil
  end
  local buf = vim.api.nvim_win_get_buf(win)
  if vim.bo[buf].buftype ~= '' then
    return nil
  end
  return vim.api.nvim_buf_get_name(buf)
end

---Returns the file of the current window, or of the previous window when the current one shows a
---special buffer such as a file browser, or '' when neither shows a file.
local function default_path()
  return regular_buffer_name(vim.api.nvim_get_current_win())
    or regular_buffer_name(vim.fn.win_getid(vim.fn.winnr('#')))
    or ''
end

local function resolve_path(argument)
  local path = argument ~= '' and vim.fn.expand(argument) or default_path()
  if path == '' then
    vim.notify('glow-preview: no file to preview', vim.log.levels.ERROR)
    return nil
  end
  if vim.fn.filereadable(path) == 0 then
    vim.notify('glow-preview: cannot read ' .. path, vim.log.levels.ERROR)
    return nil
  end
  return vim.fn.fnamemodify(path, ':p')
end

local function create_preview_command(name, open_preview)
  vim.api.nvim_create_user_command(name, function(command)
    local path = resolve_path(command.args)
    if path then
      open_preview(path)
    end
  end, { nargs = '?', complete = 'file' })
end

create_preview_command('GlowPreview', function(path) require('glow-preview').open(path) end)
create_preview_command('GlowPreviewSplit', function(path) require('glow-preview').open_in_split(path) end)

local group = vim.api.nvim_create_augroup('glow-preview', { clear = true })

vim.api.nvim_create_autocmd('WinResized', {
  group = group,
  callback = function() require('glow-preview').rerender_outdated(vim.v.event.windows) end,
})

vim.api.nvim_create_autocmd('OptionSet', {
  group = group,
  pattern = 'background',
  callback = function() require('glow-preview').rerender_outdated(vim.api.nvim_list_wins()) end,
})
