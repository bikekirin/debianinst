return {
  {
    'preservim/nerdtree',
    config = function()
      vim.g.NERDTreeShowHidden = 1 -- 隠しファイルを表示
      -- Ctrl + t でファイルツリーをトグル開閉
      vim.keymap.set('n', '<C-t>', '<cmd>NERDTreeToggle<CR>', { desc = 'NERDTreeトグル' })
    end,
  },
}
