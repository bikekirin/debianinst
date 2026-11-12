--------------------------------------------------------------------------------
-- 基本設定
--------------------------------------------------------------------------------
-- Neovimでは nocompatible, syntax on, filetype plugin indent on はデフォルトで有効です
vim.opt.visualbell = true         -- ビープ音無効化
vim.opt.clipboard = "unnamedplus" -- システムクリップボードと連携

--------------------------------------------------------------------------------
-- UI設定
--------------------------------------------------------------------------------
-- 行番号を表示したい場合は vim.opt.number = true に変更してください
vim.opt.number = true           -- プラグイン環境では行番号表示が一般的でおすすめ
vim.opt.relativenumber = true   -- 相対行番号表示
vim.opt.cursorline = true       -- カーソル行ハイライト
vim.opt.cursorcolumn = true     -- カーソル列ハイライト
vim.opt.showmatch = true        -- 対応する括弧をハイライト
vim.opt.laststatus = 2          -- 常にステータスラインを表示
vim.opt.showmode = true         -- 現在のモードを表示

--------------------------------------------------------------------------------
-- 検索設定
--------------------------------------------------------------------------------
vim.opt.hlsearch = true         -- 検索結果をハイライト
vim.opt.incsearch = true        -- インクリメンタルサーチ

--------------------------------------------------------------------------------
-- 編集設定
--------------------------------------------------------------------------------
vim.opt.autoindent = true       -- 自動インデント
vim.opt.expandtab = true        -- タブをスペースに変換
vim.opt.tabstop = 4             -- タブ幅
vim.opt.shiftwidth = 2          -- インデント幅

--------------------------------------------------------------------------------
-- Leaderキーとマッピング
--------------------------------------------------------------------------------
vim.g.mapleader = ","           -- Leaderキーをカンマ (,) に設定

local keymap = vim.keymap.set

-- Leaderマッピング
keymap('n', '<Leader>w', '<cmd>w<CR>', { desc = 'ファイル保存' })
keymap('n', '<Leader>q', '<cmd>q<CR>', { desc = '終了' })
keymap('n', '<Leader>h', '<cmd>nohlsearch<CR>', { desc = 'ハイライト消去' })

-- 便利なマッピング
keymap('i', 'jj', '<Esc>', { silent = true, desc = 'jjでノーマルモードへ' })

-- ウィンドウ間の移動を簡単に (<C-w> + h/j/k/l の短縮)
keymap('n', '<C-h>', '<C-w>h', { desc = '左ウィンドウへ移動' })
keymap('n', '<C-j>', '<C-w>j', { desc = '下ウィンドウへ移動' })
keymap('n', '<C-k>', '<C-w>k', { desc = '上ウィンドウへ移動' })
keymap('n', '<C-l>', '<C-w>l', { desc = '右ウィンドウへ移動' })

--------------------------------------------------------------------------------
-- コマンド定義
--------------------------------------------------------------------------------
-- :Vimrc で設定ファイルを開く
vim.api.nvim_create_user_command('Vimrc', 'edit $MYVIMRC', { desc = '設定ファイルを開く' })
-- :ReloadVimrc で設定を再読み込み
vim.api.nvim_create_user_command('ReloadVimrc', 'source $MYVIMRC', { desc = '設定再読み込み' })

--------------------------------------------------------------------------------
-- ファイルタイプ別設定 (autocmd)
--------------------------------------------------------------------------------
local ft_group = vim.api.nvim_create_augroup('filetype_settings', { clear = true })

-- Python: タブ幅 4
vim.api.nvim_create_autocmd('FileType', {
  group = ft_group,
  pattern = 'python',
  callback = function()
    vim.opt_local.tabstop = 4
    vim.opt_local.shiftwidth = 4
  end,
})

-- JavaScript, HTML, CSS: インデント幅 2
vim.api.nvim_create_autocmd('FileType', {
  group = ft_group,
  pattern = { 'javascript', 'html', 'css' },
  callback = function()
    vim.opt_local.tabstop = 2
    vim.opt_local.shiftwidth = 2
  end,
})

-- Markdown: スペルチェック有効
vim.api.nvim_create_autocmd('FileType', {
  group = ft_group,
  pattern = 'markdown',
  callback = function()
    vim.opt_local.spell = true
  end,
})

--------------------------------------------------------------------------------
-- プラグイン管理: Lazy.nvim (ai.md および Neovim推奨構成)
--------------------------------------------------------------------------------
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.runtimepath:prepend(lazypath)

-- lua/plugins/ ディレクトリ内のプラグイン設定を自動ロード
require("lazy").setup("plugins")
