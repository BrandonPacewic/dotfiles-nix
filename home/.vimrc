set incsearch
set ignorecase
set smartcase

set scrolloff=8
set wrap
set linebreak
set breakindent
set showbreak=↪
set number
set relativenumber
set conceallevel=0

set hlsearch
set termguicolors
set colorcolumn=119
set spelllang=en_us

set title
set titlestring=%<%F%=%l/%L\ -\ vim
set icon
set iconstring=

set mouse=a
set showcmd
set showmode
set ruler
set rulerformat=%l,%v\ %P
set confirm
set errorbells

set undolevels=1000
set undofile
set undodir=~/.local/share/vim/undodir
set backspace=indent,eol,start

set tabstop=4
set shiftwidth=4
set softtabstop=4
set expandtab
set autoindent
set copyindent

set nofoldenable
set timeout
set timeoutlen=1000
set ttimeout
set ttimeoutlen=50

set backup
set backupdir=~/.local/share/vim/backup
set autoread
set swapfile
set directory=~/.local/share/vim/swap
set updatetime=300

set history=1000
set wildmenu

set encoding=utf-8
set fileencoding=utf-8

if !isdirectory(expand('~/.local/share/vim/undodir'))
    call mkdir(expand('~/.local/share/vim/undodir'), 'p')
endif

if !isdirectory(expand('~/.local/share/vim/backup'))
    call mkdir(expand('~/.local/share/vim/backup'), 'p')
endif

if !isdirectory(expand('~/.local/share/vim/swap'))
    call mkdir(expand('~/.local/share/vim/swap'), 'p')
endif

let mapleader = " "

nnoremap <leader>ev :e ~/.vimrc<CR>
nnoremap <leader>sv :source $MYVIMRC<CR>

nnoremap <leader>w :w<CR>
nnoremap <leader>q :q<CR>

highlight ExtraWhitespace ctermbg=red guibg=red
match ExtraWhitespace /\s\+$/
autocmd BufWinEnter * match ExtraWhitespace /\s\+$/
autocmd InsertEnter * match ExtraWhitespace /\s\+\%#\@<!$/
autocmd InsertLeave * match ExtraWhitespace /\s\+$/

function! StripTrailingWhitespace()
    if exists('b:noStripWhitespace')
        return
    endif
    %s/\s\+$//e
endfunction
autocmd BufWritePre * call StripTrailingWhitespace()
