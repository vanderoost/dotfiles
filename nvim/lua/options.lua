vim.o.undofile = true
vim.o.clipboard = 'unnamedplus'

vim.o.signcolumn = "yes"
vim.o.laststatus = 0          -- Only one line of crap at the bottom instead of two
vim.opt.shortmess:remove('F') -- Show file name when switching buffers

vim.o.shiftwidth = 2
vim.o.tabstop = 2
vim.o.expandtab = true
vim.o.textwidth = 88
vim.o.breakindent = true
vim.o.scrolloff = 4
vim.o.mousescroll = 'ver:1,hor:1' -- Way smoother scrolling
vim.o.smoothscroll = true         -- Scroll wrapped lines line by line

vim.o.splitright = true
vim.o.splitbelow = true

vim.o.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

vim.o.winborder = 'rounded'

vim.api.nvim_create_autocmd('TextYankPost', { -- Flash the yank
  callback = function() vim.hl.on_yank() end,
})

vim.o.completeopt = 'menuone,noinsert,popup'
vim.g.c_syntax_for_h = true -- Treat .h files as C instead of C++
