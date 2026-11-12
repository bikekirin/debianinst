return {
  {
    'akinsho/toggleterm.nvim',
    version = "*",
    config = function()
      require('toggleterm').setup({
        size = 20,
        direction = 'horizontal',
        open_mapping = [[<c-\>]], -- Ctrl + \ でターミナル開閉
      })
      -- ターミナルモードでの脱出 (Escでノーマルモードへ)
      vim.keymap.set('t', '<Esc>', [[<C-\><C-n>]], { desc = 'ターミナルノーマルモード' })
    end,
  },
}
