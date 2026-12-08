local snippets = {
  c = {
    ['for'] = 'for (size_t $1 = 0; $1 < $2; ++$1) {\n\t$0\n}',
    ['guard'] = function()
      local stem = vim.fn.expand('%:t:r'):gsub('[^%w]', '_'):upper()
      return ('#ifndef _%s_H\n#define _%s_H\n\n$0\n\n#endif // _%s_H'):format(
        stem,
        stem,
        stem
      )
    end,
    ['if'] = 'if ($1) {\n\t$0\n}',
    ['main'] = 'int main(void) {\n\t$0\n\n\treturn 0;\n}',
  },
}

vim.keymap.set('i', '<C-j>', function()
  local col = vim.fn.col('.') - 1
  local word = vim.api.nvim_get_current_line():sub(1, col):match('[%w_]+$')
  local body = word and (snippets[vim.bo.filetype] or {})[word]

  if not body then
    return
  end

  if type(body) == 'function' then
    body = body()
  end

  local line = vim.fn.line('.') - 1
  vim.api.nvim_buf_set_text(0, line, col - #word, line, col, {})
  vim.snippet.expand(body)
end, { desc = 'Expand snippet' })
