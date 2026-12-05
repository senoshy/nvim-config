return {
  'folke/todo-comments.nvim',
  dependencies = { 'nvim-lua/plenary.nvim' },
  event = { 'BufReadPost', 'BufNewFile' },
  cmd = { 'TodoTrouble', 'TodoFzfLua', 'TodoQuickFix' },
  keys = {
    { ']t', function() require('todo-comments').jump_next() end, desc = 'Next TODO comment' },
    { '[t', function() require('todo-comments').jump_prev() end, desc = 'Previous TODO comment' },
    {
      '<leader>xt',
      function()
        pcall(vim.cmd.packadd, 'trouble')
        vim.cmd('TodoTrouble')
      end,
      desc = 'TODOs (Trouble)',
    },
    {
      '<leader>st',
      function()
        pcall(vim.cmd.packadd, 'fzf')
        vim.cmd('TodoFzfLua')
      end,
      desc = '[S]earch [T]ODOs',
    },
  },
  opts = {},
}
