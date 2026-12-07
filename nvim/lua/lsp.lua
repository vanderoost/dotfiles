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

-- Linting
vim.diagnostic.config {
  signs = { text = { ERROR = '●', WARN = '●', INFO = '●', HINT = '●' }, },
  jump = {
    on_jump = function(_, bufnr) -- Show the issue after jumping with ]d / [d
      vim.diagnostic.open_float { bufnr = bufnr, scope = 'cursor', focus = false }
    end,
  },
}
