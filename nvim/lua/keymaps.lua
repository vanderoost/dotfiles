vim.g.mapleader = ' '

vim.keymap.set('n', '<C-S>', '<cmd>wall<CR>', { desc = 'Save all modified buffers' })
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>', { desc = 'Clear search highlight' })

vim.keymap.set('n', 'n', 'nzz', { desc = 'Centered cursor while jumping next' })
vim.keymap.set('n', 'N', 'Nzz', { desc = 'Centered cursor while jumping prev' })

vim.keymap.set('n', 'J', 'mzJ`z', { desc = 'Keep cursor location while joining lines' })

vim.keymap.set('n', 'c*', '*Ncgn', { desc = 'Change all occurrences of a word' })

vim.keymap.set('v', 'J', ":m '>+1<CR>gv=gv", { desc = 'Move selected lines down' })
vim.keymap.set('v', 'K', ":m '<-2<CR>gv=gv", { desc = 'Move selected lines up' })

vim.keymap.set('n', '<leader>m', '<cmd>make<CR>', { desc = 'Run [m]ake' })

vim.keymap.set(
  'i',
  '<CR>',
  function()
    return vim.fn.pumvisible() == 1 and '<C-e><CR>' or '<CR>'
  end,
  { expr = true, desc = "Don't accept autocompletes when trying to enter a new line" }
)
