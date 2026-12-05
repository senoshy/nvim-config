return {
  'stevearc/overseer.nvim',
  cmd = { 'OverseerRun', 'OverseerToggle', 'OverseerBuild', 'OverseerTaskAction' },
  keys = {
    { '<leader>or', '<cmd>OverseerRun<CR>', desc = '[O]verseer: [R]un task' },
    { '<leader>ot', '<cmd>OverseerToggle<CR>', desc = '[O]verseer: [T]oggle panel' },
    { '<leader>oa', '<cmd>OverseerTaskAction<CR>', desc = '[O]verseer: Task [A]ction' },
  },
  opts = {},
}
