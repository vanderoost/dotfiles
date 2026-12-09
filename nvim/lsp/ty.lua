return {
  filetypes = { 'python' },
  root_markers = { 'ty.toml', 'pyproject.toml', '.git' },
  cmd = function(dispatchers, config)
    local exe = 'ty'

    -- Prefer the project's .venv version if it has one
    if config.root_dir then
      local venv_exe = vim.fs.joinpath(config.root_dir, '.venv', 'bin', 'ty')
      if vim.uv.fs_stat(venv_exe) then
        exe = venv_exe
      end
    end

    return vim.lsp.rpc.start({ exe, 'server' }, dispatchers, { cwd = config.root_dir })
  end,
}
