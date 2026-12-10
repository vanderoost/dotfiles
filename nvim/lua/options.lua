vim.o.signcolumn = 'yes' -- Always on, so no jumping when gutter icons toggle
vim.o.laststatus = 0 -- Only one line of crap at the bottom instead of two
vim.opt.shortmess:remove('F') -- Show file name when switching buffers

vim.o.shiftwidth = 2
vim.o.tabstop = 2
vim.o.expandtab = true
vim.o.textwidth = 88 -- Inspired by Black
vim.o.breakindent = true -- Indent wrapped lines
vim.o.scrolloff = 4
vim.o.mousescroll = 'ver:1,hor:1' -- Way smoother scrolling
vim.o.smoothscroll = true -- Scroll wrapped lines line by line

vim.o.splitright = true
vim.o.splitbelow = true

vim.o.ignorecase = true
vim.o.smartcase = true

vim.o.undofile = true
vim.o.clipboard = 'unnamedplus' -- Use the system clipboard for yanking / pasting

vim.o.winborder = 'rounded'

vim.g.c_syntax_for_h = true -- For .h files use C syntax instead of C++

-- Show certain types of whitespace
vim.o.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

-- fuzzy: Enable fuzzy-matching for completion candidates
-- menuone: Use the popup menu also when there is only one match
-- noinsert: Select the first match, but do not insert until we hit <C-y>
-- popup: Show extra information about the currently selected match
vim.o.completeopt = 'fuzzy,menuone,noinsert,popup'

-- When hitting o/O while on a comment line, don't continue the comment
vim.api.nvim_create_autocmd('FileType', {
  callback = function()
    vim.opt_local.formatoptions:remove('o')
  end,
})

vim.api.nvim_create_autocmd('TextYankPost', { -- Flash the yank
  callback = function()
    vim.hl.on_yank()
  end,
})
