return {
  'folke/persistence.nvim',
  event = 'BufReadPre',
  keys = {
    { '<leader>qs', function() require('persistence').load() end, desc = '[Q]uit/Session: Restore [S]ession' },
    { '<leader>ql', function() require('persistence').load({ last = true }) end, desc = '[Q]uit/Session: Restore [L]ast session' },
    { '<leader>qd', function() require('persistence').stop() end, desc = '[Q]uit/Session: [D]on\'t save session' },
  },
  opts = {},
}
