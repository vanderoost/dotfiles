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

-- KEYMAPS
local nmap = function(k, f, d) vim.keymap.set('n', k, f, { desc = d }) end
local vmap = function(k, f, d) vim.keymap.set('v', k, f, { desc = d }) end

vim.g.mapleader = ' '

nmap('<Esc>', '<cmd>nohlsearch<CR>', 'Clear the search highlights')
nmap('<C-S>', '<cmd>wall<CR>', 'Save all modified buffers (write all)')

nmap('n', 'nzz', 'Keep cursor centered while jumping next')
nmap('N', 'Nzz', 'Keep cursor centered while jumping prev')

nmap('J', 'mzJ`z', 'Keep cursor in place while joining lines')

nmap('c*', '*Ncgn', 'Change all occurences of a word')

vmap('J', ":m '>+1<CR>gv=gv", 'Move selected lines down')
vmap('K', ":m '<-2<CR>gv=gv", 'Move selected lines up')

nmap('<leader>m', '<cmd>make<CR>', 'Run [m]ake')

vim.keymap.set('i', '<CR>', function()
  return vim.fn.pumvisible() == 1 and '<C-e><CR>' or '<CR>'
end,
  { expr = true, desc = "Don't accidentally accept autocompletes when typing a new line" })

-- PLUGINS
vim.pack.add {
  'https://github.com/stevearc/oil.nvim',
  'https://github.com/folke/tokyonight.nvim',
  'https://github.com/nvim-treesitter/nvim-treesitter',
  'https://github.com/nvim-telescope/telescope.nvim',
  'https://github.com/nvim-lua/plenary.nvim', -- Soon to be terminated
  'https://github.com/lewis6991/gitsigns.nvim',
}

-- Oil
require('oil').setup({
  delete_to_trash = true,
  skip_confirm_for_simple_edits = true,
  keymaps = { ["<C-s>"] = false, }
})
nmap('-', '<cmd>Oil<CR>', 'Open parent directory')


-- LSP
vim.o.completeopt = 'menuone,noinsert,popup'
vim.g.c_syntax_for_h = true -- Treat .h files as C instead of C++
vim.lsp.enable { 'clangd' }
vim.lsp.config('clangd', {
  cmd = { 'clangd' },
  filetypes = { 'c' },
  root_markers = { 'Makefile', '.git' },
})
vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(args)
    local client = assert(vim.lsp.get_client_by_id(args.data.client_id))

    -- Format on save
    if client:supports_method('textDocument/formatting') then
      vim.api.nvim_create_autocmd('BufWritePre', {
        buffer = args.buf,
        callback = function() vim.lsp.buf.format { bufnr = args.buf, id = client.id } end,
      })
    end

    -- Autocomplete A
    local provider = client.server_capabilities.completionProvider
    if not provider then return end
    local chars = provider.triggerCharacters or {}
    for c in ('abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_'):gmatch('.') do
      if not vim.list_contains(chars, c) then table.insert(chars, c) end
    end
    provider.triggerCharacters = chars
    vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })

    -- Autocomplete B (https://youtu.be/otRvw9neQkg)
    -- if client:supports_method("textDocument/completion") then
    --   vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })
    -- end
  end,
})

-- LSP Linting
vim.diagnostic.config {
  signs = { text = { ERROR = '●', WARN = '●', INFO = '●', HINT = '●' }, },
  jump = {
    on_jump = function(_, bufnr) -- Show the issue after jumping with ]d / [d
      vim.diagnostic.open_float { bufnr = bufnr, scope = 'cursor', focus = false }
    end,
  },
}

-- Treesitter
vim.api.nvim_create_autocmd('FileType', {
  callback = function() pcall(vim.treesitter.start) end,
})
require('nvim-treesitter').install { 'make', 'bash' }

-- Colorscheme
require('tokyonight').setup {
  style = 'night',
  transparent = true,
  styles = { floats = 'transparent', sidebars = 'transparent' },
}
vim.cmd.colorscheme 'tokyonight'

-- Telescope
require('telescope').setup()
local builtin = require 'telescope.builtin'
nmap('<leader><leader>', builtin.buffers, 'Search buffers')
nmap('<leader>sf', builtin.find_files, '[S]earch [F]iles')
nmap('<leader>sg', builtin.live_grep, '[S]earch with [G]rep')
nmap('<leader>sh', builtin.help_tags, '[S]earch [H]elp')
nmap('<leader>sm', function()
  builtin.man_pages {
    sections = { "ALL" },
    -- Way faster than the default
    man_cmd = { 'sh', '-c', [[s=123; manpath -q | tr : '\n' | while read -r d; do ls -f "$d"/man[$s] 2>/dev/null; done | sed -n "s/\.\([$s]\)\$/(\1) - /p" | sort -u]] },
  }
end, '[S]earch [M]an pages')


-- SNIPPETS
local snippets = {
  c = {
    ['main'] = 'int main(void) {\n\t$0\n\n\treturn 0;\n}',
    ['for'] = 'for (size_t $1 = 0; $1 < $2; ++$1) {\n\t$0\n}',
    ['guard'] = function()
      local stem = vim.fn.expand('%:t:r'):gsub('[^%w]', '_'):upper()
      return ('#ifndef _%s_H\n#define _%s_H\n\n$0\n\n#endif // _%s_H'):format(
        stem, stem, stem
      )
    end,
  },
}

vim.keymap.set('i', '<C-j>', function()
  local col = vim.fn.col '.' - 1
  local word = vim.api.nvim_get_current_line():sub(1, col):match '[%w_]+$'
  local body = word and (snippets[vim.bo.filetype] or {})[word]

  if not body then return end

  if type(body) == 'function' then body = body() end

  local row = vim.fn.line '.' - 1
  vim.api.nvim_buf_set_text(0, row, col - #word, row, col, {})
  vim.snippet.expand(body)
end, { desc = 'Expand snippet' })
