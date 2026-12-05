return {
  'mrcjkb/rustaceanvim',
  version = '^6',
  ft = { 'rust' },
  config = function()
    vim.g.rustaceanvim = {
      server = {
        on_attach = function(_, bufnr)
          local function map(lhs, rhs, desc)
            vim.keymap.set('n', lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
          end

          map('K', function() vim.cmd.RustLsp({ 'hover', 'actions' }) end, 'Rust: Hover actions')
          map('<leader>rr', function() vim.cmd.RustLsp('runnables') end, '[R]ust: [R]unnables')
          map('<leader>rd', function() vim.cmd.RustLsp('debuggables') end, '[R]ust: [D]ebuggables')
          map('<leader>rt', function() vim.cmd.RustLsp('testables') end, '[R]ust: [T]estables')
          map('<leader>rm', function() vim.cmd.RustLsp('expandMacro') end, '[R]ust: Expand [M]acro')
          map('<leader>re', function() vim.cmd.RustLsp('explainError') end, '[R]ust: [E]xplain error')
          map('<leader>rc', function() vim.cmd.RustLsp('openCargo') end, '[R]ust: Open [C]argo.toml')
          map('<leader>rp', function() vim.cmd.RustLsp('parentModule') end, '[R]ust: [P]arent module')
          map('<leader>rj', function() vim.cmd.RustLsp('joinLines') end, '[R]ust: [J]oin lines')
        end,
        default_settings = {
          ['rust-analyzer'] = {
            cargo = { allFeatures = true },
            check = { command = 'clippy' },
            procMacro = { enable = true },
            completion = {
              autoimport = { enable = true },
              fullFunctionSignatures = { enable = true },
            },
            inlayHints = {
              bindingModeHints = { enable = true },
              chainingHints = { enable = true },
              closingBraceHints = { minLines = 15 },
              parameterHints = { enable = true },
              typeHints = { enable = true },
            },
          },
        },
      },
    }

    -- In opt-pack mode, packadd runs during the first FileType=rust event so
    -- Neovim has already passed ftplugin lookup for this buffer; trigger it now.
    if vim.bo.filetype == 'rust' then
      vim.cmd('runtime! ftplugin/rust.lua')
    end
  end,
}
