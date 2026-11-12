return {
  {
    'github/copilot.vim',
    config = function()
      -- Copilotの基本設定
      -- Tabキーで補完受け入れ
      -- :Copilot setup で初回認証を行います
      vim.g.copilot_no_tab_map = false
    end,
  },
}
