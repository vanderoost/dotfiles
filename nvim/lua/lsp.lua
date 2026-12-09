vim.lsp.enable({
  -- C
  'clangd',
  -- Lua
  'lua_ls',
  'stylua',
  -- Python
  'ruff',
  'ty',
})

-- Enable auto-completion when an LSP server attaches to the buffer
vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(ev)
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))

    if client:supports_method('textDocument/completion') then
      local provider = assert(client.server_capabilities.completionProvider)
      local chars = provider.triggerCharacters or {}

      for c in ('ABCDEFGHIJKLMNOPQRSTUVWXYZ_abcdefghijklmnopqrstuvwxyz'):gmatch('.') do
        if not vim.list_contains(chars, c) then
          table.insert(chars, c)
        end
      end

      provider.triggerCharacters = chars
      vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
    end
  end,
})

-- Run the LSP server's "organize imports" code action synchronously (if it has one)
local function organize_imports(client, bufnr)
  -- Only ask servers that have an organize-imports action
  local provider = client.server_capabilities.codeActionProvider
  local kinds = type(provider) == 'table' and provider.codeActionKinds or {}
  local supported = vim.iter(kinds):any(function(kind)
    return vim.startswith(kind, 'source.organizeImports')
  end)
  if not supported then
    return
  end

  local params = {
    textDocument = vim.lsp.util.make_text_document_params(bufnr),
    range = {
      start = { line = 0, character = 0 },
      ['end'] = { line = vim.api.nvim_buf_line_count(bufnr), character = 0 },
    },
    context = { only = { 'source.organizeImports' }, diagnostics = {} },
  }
  local response = client:request_sync('textDocument/codeAction', params, 1000, bufnr)

  for _, action in ipairs(response and response.result or {}) do
    -- Some servers (like ruff) only send the edit when asked to "resolve" the action
    if not action.edit then
      local resolved = client:request_sync('codeAction/resolve', action, 1000, bufnr)
      action = resolved and resolved.result or action
    end
    if action.edit then
      vim.lsp.util.apply_workspace_edit(action.edit, client.offset_encoding)
    end
  end
end

-- Organize imports + format on save
vim.api.nvim_create_autocmd('BufWritePre', {
  group = vim.api.nvim_create_augroup('my.lsp.format', {}),
  callback = function(ev)
    local function clients(method)
      return vim.lsp.get_clients({ bufnr = ev.buf, method = method })
    end

    for _, client in ipairs(clients('textDocument/codeAction')) do
      organize_imports(client, ev.buf)
    end
    if #clients('textDocument/formatting') > 0 then
      vim.lsp.buf.format({ bufnr = ev.buf })
    end
  end,
})

-- Diagnostics
vim.diagnostic.config({
  signs = { text = { ERROR = '●', WARN = '●', INFO = '●', HINT = '●' } },
  jump = {
    on_jump = function(_, bufnr) -- Show the diagnostic modal when jumping with ]d / [d
      vim.diagnostic.open_float({ bufnr = bufnr, scope = 'cursor', focus = false })
    end,
  },
})
