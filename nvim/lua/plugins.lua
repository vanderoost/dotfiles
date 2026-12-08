vim.pack.add({
  'https://github.com/stevearc/oil.nvim',
  'https://github.com/nvim-treesitter/nvim-treesitter',
  'https://github.com/folke/tokyonight.nvim',
  'https://github.com/nvim-telescope/telescope.nvim',
  'https://github.com/nvim-lua/plenary.nvim', -- Required for Telescope (for now)
  'https://github.com/lewis6991/gitsigns.nvim',
})

-- Oil
require('oil').setup({
  delete_to_trash = true,
  skip_confirm_for_simple_edits = true,
  keymaps = { ['<C-s>'] = false },
})
vim.keymap.set('n', '-', '<cmd>Oil<CR>', { desc = 'Open parent directory' })

-- Treesitter
require('nvim-treesitter').install({ 'make', 'bash' })
vim.api.nvim_create_autocmd('FileType', {
  callback = function()
    pcall(vim.treesitter.start)
  end,
})

-- Tokyonight
require('tokyonight').setup({
  style = 'night',
  transparent = true,
  styles = { floats = 'transparent' },
})
vim.cmd.colorscheme('tokyonight')

-- Telescope
local builtin = require('telescope.builtin')
vim.keymap.set('n', '<leader><leader>', builtin.buffers, { desc = 'Search buffers' })
vim.keymap.set('n', '<leader>sf', builtin.find_files, { desc = '[S]earch [F]iles' })
vim.keymap.set('n', '<leader>sg', builtin.live_grep, { desc = '[S]earch with [G]rep' })
vim.keymap.set('n', '<leader>sh', builtin.help_tags, { desc = '[S]earch [H]elp' })
vim.keymap.set('n', '<leader>sm', function()
  builtin.man_pages({
    sections = { 'ALL' },
    -- Way faster than the default
    man_cmd = {
      'sh',
      '-c',
      [[s=123; manpath -q | tr : '\n' | while read -r d; do ls -f "$d"/man[$s] 2>/dev/null; done | sed -n "s/\.\([$s]\)\$/(\1) - /p" | sort -u]],
    },
  })
end, { desc = '[S]earch [M]an pages' })

-- Gitsigns
local gitsigns = require('gitsigns')
gitsigns.setup({
  on_attach = function(bufnr)
    local function map(mode, l, r, desc)
      vim.keymap.set(mode, l, r, { buffer = bufnr, desc = desc })
    end

    map(
      'n',
      '<leader>gq',
      gitsigns.setqflist,
      'Add hunks in the current buffer to the quickfix list'
    )
    map('n', '<leader>gQ', function()
      gitsigns.setqflist('all')
    end, 'Add all hunks to the quickfix list')
    map('n', '<leader>gh', gitsigns.preview_hunk, 'Preview hunk of the current line')
    map('n', '<leader>gb', gitsigns.blame_line, 'Git blame current line')
  end,
})
