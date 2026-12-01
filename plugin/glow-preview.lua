if vim.g.loaded_glow_preview then
  return
end
vim.g.loaded_glow_preview = true

local function resolve_path(argument)
  local path = argument ~= '' and vim.fn.expand(argument) or vim.api.nvim_buf_get_name(0)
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

vim.api.nvim_create_autocmd('WinResized', {
  group = vim.api.nvim_create_augroup('glow-preview', { clear = true }),
  callback = function() require('glow-preview').rerender_resized(vim.v.event.windows) end,
})
