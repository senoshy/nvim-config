return {
  'nvim-treesitter/nvim-treesitter-context',
  event = { 'BufReadPost', 'BufNewFile' },
  dependencies = { 'nvim-treesitter/nvim-treesitter' },
  main = 'treesitter-context',
  opts = {
    max_lines = 3,
    trim_scope = 'outer',
  },
}
