return {
  dir = vim.fn.expand('~/projects/entropia-wl/nvim'),
  name = 'entropia.nvim',
  lazy = false,
  priority = 1100,
  opts = {
    transparent = true,
    watch = true,
  },
  config = function(_, opts)
    if vim.g.colors_name ~= 'entropia' then
      require('entropia').setup(opts)
      vim.cmd.colorscheme 'entropia'
    end
  end,
}
