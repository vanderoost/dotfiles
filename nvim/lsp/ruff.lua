return {
  filetypes = { 'python' },
  root_markers = { 'pyproject.toml', 'ruff.toml', '.ruff.toml', '.git' },
  cmd = function(dispatchers, config)
    local exe = 'ruff'

    -- Prefer the project's .venv version if it has one
    if config.root_dir then
      local venv_exe = vim.fs.joinpath(config.root_dir, '.venv', 'bin', 'ruff')
      if vim.uv.fs_stat(venv_exe) then
        exe = venv_exe
      end
    end

    return vim.lsp.rpc.start({ exe, 'server' }, dispatchers, { cwd = config.root_dir })
  end,

  -- Outsource auto-complete to ty
  on_init = function(client)
    client.server_capabilities.hoverProvider = false
  end,
}
