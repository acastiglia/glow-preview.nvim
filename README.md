# glow-preview.nvim

Preview Markdown files in Neovim with [glow](https://github.com/charmbracelet/glow).

- Opens the preview as a buffer or in a split, and `q` leaves it.
- Follows `background`, so glow renders with its light or dark style.
- Trims the terminal's `[Process exited 0]` line, so the buffer ends at the last line of output.
- Re-renders when the preview's window width or `background` changes.

## Requirements

- Neovim 0.11 or later
- `glow` on `$PATH`

## Installation

With the built-in `vim.pack` (Neovim 0.12+):

```lua
vim.pack.add({ 'https://github.com/acastiglia/glow-preview.nvim' })
```

Any other plugin manager works the same way. The plugin needs no `setup()` call.

## Usage

| Command                    | Opens the preview                                                    |
|----------------------------|----------------------------------------------------------------------|
| `:GlowPreview [file]`      | as a new buffer, in the current window or the previous one when the current window is a file browser |
| `:GlowPreviewSplit [file]` | in a full-height split on the far right                              |

Without `[file]`, both commands preview the current buffer's file, or the previous window's file when
the current buffer is a file browser or other special buffer.

The same actions are available from Lua as `require('glow-preview').open(path)` and
`require('glow-preview').open_in_split(path)`, which is handy for mapping a key in a file browser.
See `:help glow-preview` for an example with NERDTree.

## License

MIT
