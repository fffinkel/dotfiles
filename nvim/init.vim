
" set nocompatible
" filetype off

" set fo+=t
" set rtp+=$GOROOT/misc/vim
" filetype plugin indent on
" syntax on

" au BufRead,BufFilePre,BufNewFile *.md setlocal textwidth=80 filetype=markdown

" scriptencoding utf-8
" set encoding=utf-8

" source ~/.vim/plugins.vim
source ~/.vim/settings.vim
source ~/.vim/mappings.vim

" set completeopt+=longest,noselect,menuone,preview

" set re=2

" Plugin manager setup (assuming using vim-plug)
" Make sure you have vim-plug installed first
call plug#begin('~/.local/share/nvim/plugged')

" Treesitter for better syntax handling and tag management
Plug 'nvim-treesitter/nvim-treesitter', {'do': ':TSUpdate'}

" Motion and navigation
Plug 'phaazon/hop.nvim'
" Alternative: Plug 'ggandor/leap.nvim'

" Highlight words under cursor
Plug 'RRethy/vim-illuminate'

" Markdown support
Plug 'plasticboy/vim-markdown'

" URL handling
Plug 'felipec/vim-sanegx'
" Alternative: Plug 'xiyaowong/link-visitor.nvim'

" Commenting
" Plug 'numToStr/Comment.nvim'
Plug 'tpope/vim-commentary'

" Fuzzy finding and searching
Plug 'nvim-telescope/telescope.nvim'
Plug 'nvim-lua/plenary.nvim'  " Required by telescope

" Go development
Plug 'ray-x/go.nvim'
Plug 'neovim/nvim-lspconfig'  " Required for LSP support

" YAML support
Plug 'cuducos/yaml.nvim'

" Copilot
" Plug 'github/copilot.vim'
Plug 'zbirenbaum/copilot.lua'

" Initialize plugin system
call plug#end()

" Plugin configurations (some plugins require additional setup)
" require('Comment').setup()
lua << EOF
require('hop').setup()
require('go').setup()
vim.opt.termguicolors = true
require'nvim-treesitter.configs'.setup {
  ensure_installed = { "go" },
  sync_install = false,
  auto_install = true,
  highlight = {
    enable = true,
  },
  indent = {
    enable = true
  }
}
require'lspconfig'.gopls.setup{
  cmd = {'gopls'},
  settings = {
    gopls = {
      analyses = {
        unusedparams = true,
      },
      staticcheck = true,
    },
  },
}
require'lspconfig'.gopls.setup{}
EOF
