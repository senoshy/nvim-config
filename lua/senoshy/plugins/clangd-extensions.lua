return {
  'p00f/clangd_extensions.nvim',
  ft = { 'c', 'cpp', 'objc', 'objcpp' },
  config = function()
    require('clangd_extensions').setup({
      inlay_hints = {
        inline = true,
      },
    })

    vim.api.nvim_create_autocmd('LspAttach', {
      group = vim.api.nvim_create_augroup('user-clangd-ext', { clear = true }),
      callback = function(event)
        local client = vim.lsp.get_client_by_id(event.data.client_id)
        if not client or client.name ~= 'clangd' then
          return
        end
        local function map(lhs, rhs, desc)
          vim.keymap.set('n', lhs, rhs, { buffer = event.buf, silent = true, desc = desc })
        end
        map('<leader>ch', '<cmd>ClangdSwitchSourceHeader<CR>', '[C]langd: Switch source/[H]eader')
        map('<leader>cA', '<cmd>ClangdAST<CR>', '[C]langd: View [A]ST')
        map('<leader>cm', '<cmd>ClangdMemoryUsage<CR>', '[C]langd: [M]emory usage')
        map('<leader>ct', '<cmd>ClangdTypeHierarchy<CR>', '[C]langd: [T]ype hierarchy')
      end,
    })
  end,
}
