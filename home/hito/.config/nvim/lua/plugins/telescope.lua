return {
  {
    'nvim-telescope/telescope.nvim',
    tag = '0.1.8',
    dependencies = {
      'nvim-lua/plenary.nvim',
      'nvim-tree/nvim-web-devicons',
    },
    config = function()
      local telescope = require('telescope')
      telescope.setup({
        defaults = {
          file_ignore_patterns = { 'node_modules', '.git/' },
        },
      })

      local map = vim.keymap.set
      -- 動画で紹介されているキーマップ
      map('n', 'fff', '<cmd>Telescope find_files<CR>', { desc = 'ファイル名検索 (find_files)' })
      map('n', 'fgr', '<cmd>Telescope live_grep<CR>', { desc = 'ファイル内検索 (live_grep)' })

      -- 追加の便利キーマップ
      map('n', '<Leader>ff', '<cmd>Telescope find_files<CR>', { desc = 'ファイル検索' })
      map('n', '<Leader>fg', '<cmd>Telescope live_grep<CR>', { desc = 'Grep検索' })
      map('n', '<Leader>fb', '<cmd>Telescope buffers<CR>', { desc = '開いているバッファ一覧' })
      map('n', '<Leader>fh', '<cmd>Telescope help_tags<CR>', { desc = 'ヘルプ検索' })
    end,
  },
}
