return {
  'NeogitOrg/neogit',
  dependencies = {
    'nvim-lua/plenary.nvim',
    'sindrets/diffview.nvim',
    'ibhagwan/fzf-lua',
  },
  cmd = 'Neogit',
  keys = {
    { '<leader>gg', '<cmd>Neogit<CR>', desc = '[G]it: Open Neo[g]it' },
  },
  opts = {
    integrations = {
      diffview = true,
      fzf_lua = true,
    },
  },
}
