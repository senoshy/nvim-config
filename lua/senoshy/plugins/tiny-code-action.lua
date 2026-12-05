return {
  'rachartier/tiny-code-action.nvim',
  dependencies = {
    'nvim-lua/plenary.nvim',
    'ibhagwan/fzf-lua',
  },
  event = 'LspAttach',
  keys = {
    {
      '<leader>ca',
      function()
        require('tiny-code-action').code_action()
      end,
      mode = { 'n', 'x' },
      desc = '[C]ode [A]ction (preview)',
    },
  },
  opts = {
    backend = 'vim',
    picker = 'fzf-lua',
  },
}
