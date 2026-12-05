return {
  'stevearc/conform.nvim',
  event = { 'BufReadPre', 'BufNewFile' },
  cmd = { 'ConformInfo' },
  keys = {
    {
      '<leader>f',
      function()
        require('conform').format({ async = true, lsp_format = 'fallback' })
      end,
      mode = '',
      desc = '[F]ormat buffer',
    },
  },
  opts = {
    notify_on_error = false,
    format_on_save = {
      timeout_ms = 1000,
      lsp_format = 'fallback',
    },
    formatters_by_ft = {
      c = { 'clang-format' },
      cpp = { 'clang-format' },
      nix = { 'alejandra' },
      python = { 'ruff_organize_imports', 'ruff_format' },
      rust = { 'rustfmt' },
    },
    formatters = {
      rustfmt = {
        prepend_args = function(_, ctx)
          local has_project_config = vim.fs.find(
            { 'rustfmt.toml', '.rustfmt.toml' },
            { path = ctx.dirname, upward = true }
          )[1]
          if has_project_config then
            return {}
          end
          return {
            '--config',
            'max_width=100,fn_call_width=30,struct_lit_width=30,array_width=30',
          }
        end,
      },
    },
  },
}
