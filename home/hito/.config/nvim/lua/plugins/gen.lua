return {
  {
    'David-Kunz/gen.nvim',
    opts = {
      model = 'qwen2.5-coder:1.5b', -- 本マシンのメモリ（約4GB）に合わせて軽量かつコード生成に強いモデルを初期値に設定（gemma3等にも変更可能）
      host = 'localhost',
      port = '11434',
      quit_map = 'q',
      display_mode = "vertical-split",
      show_prompt = true,
      show_model = true,
      retry_map = '<C-r>',
      init = function(options)
        pcall(io.popen, 'ollama serve > /dev/null 2>&1 &')
      end,
    },
    config = function(_, opts)
      require('gen').setup(opts)

      local map = vim.keymap.set
      -- ai.mdで紹介されているキーマップ
      map({'n', 'v'}, '<C-a>', ':Gen<CR>', { desc = 'Gen AIメニュー起動' })
      map('v', 'sum', ':Gen Summarize<CR>', { desc = 'コード要約' })
      map('v', 'rev', ':Gen Review_Code<CR>', { desc = 'コードレビュー' })
      map('n', 'chat', ':Gen Chat<CR>', { desc = 'AIチャット起動' })
    end,
  },
}
