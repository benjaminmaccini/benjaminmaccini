" Key mappings
nnoremap <SPACE> <Nop>
let mapleader=" "

" Access to the system keyboard
map <leader>y "+y
map <leader>p "+p
command W w
command Q q
command Wq wq
command WQ wq
nnoremap <Leader>wj <C-W><C-J>
nnoremap <Leader>wk <C-W><C-K>
nnoremap <Leader>wl <C-W><C-L>
nnoremap <Leader>wh <C-W><C-H>
nnoremap <Leader>n :bnext<CR>
nnoremap <C-\> <C-^>
tnoremap <Esc> <C-\><C-N>

" File gutter
let g:netrw_winsize = 25
let g:netrw_browse_split = 4
nnoremap <silent> <leader>f :Lexplore<CR>
autocmd WinEnter * if winnr('$') == 1 && &filetype ==# 'netrw' | call feedkeys(":quit\<CR>:\<BS>") | endif
autocmd FileType netrw nmap <buffer> h - | nmap <buffer> l <CR>

" General config
syntax on
filetype on
set ttyfast			 " push more characters through to the terminal per cycle
set lazyredraw                   " don't update the screen during commands
set nu
set nowrap
set backspace=indent,eol,start
set foldmethod=indent
set foldlevel=99
set autoread    		 " Auto update read-only files
set autoindent
set splitbelow
set splitright
set showmatch " Show matching brackets

" Matching settings
set hlsearch
set ignorecase
set incsearch
set smartcase

" Fuzzy search
set rtp+=/opt/homebrew/opt/fzf   " /usr/local/opt/fzf on Intel Macs

function! s:OpenMatch(line) abort
  let l:m = matchlist(a:line, '^\(.\{-}\):\(\d\+\):')
  if empty(l:m) | return | endif
  execute 'edit +' . l:m[2] . ' ' . fnameescape(l:m[1])
  normal! zz
endfunction

function! FzfGrep() abort
  if &filetype ==# 'netrw' | wincmd p | endif
  let l:rg = 'rg --line-number --no-heading --color=always --smart-case'
  call fzf#run({
        \ 'source': 'true',
        \ 'sink': function('s:OpenMatch'),
        \ 'window': {'width': 0.9, 'height': 0.8},
        \ 'options': [
        \   '--ansi', '--disabled', '--delimiter', ':', '--prompt', 'rg> ',
        \   '--bind', 'change:reload:sleep 0.1; [ -n {q} ] && ' . l:rg . ' {q} || true',
        \   '--bind', 'ctrl-f:unbind(change)+change-prompt(fzf> )+enable-search+clear-query',
        \   '--preview', 'bat --color=always --highlight-line {2} {1}',
        \   '--preview-window', '+{2}-/2',
        \ ]})
endfunction
nnoremap <silent> <leader>g :call FzfGrep()<CR>
tnoremap <expr> <Esc> &filetype ==# 'fzf' ? "\<Esc>" : "\<C-\>\<C-N>"

" llama.vim FIM completion (server: `make llama`, model Qwen2.5-Coder-0.5B)
let g:llama_config = { 'endpoint_fim': 'http://127.0.0.1:8012/infill' }

" :LlamaServer starts llama-server in the background (stopped when vim exits)
function! s:LlamaServer() abort
  if exists('s:llama_job') && job_status(s:llama_job) ==# 'run'
    echo 'llama-server already running' | return
  endif
  let s:llama_job = job_start(['llama-server',
        \ '-hf', 'ggml-org/Qwen2.5-Coder-0.5B-Q8_0-GGUF',
        \ '--port', '8012', '-ngl', '99', '-fa', 'on', '-ub', '1024', '-b', '1024',
        \ '--ctx-size', '0', '--cache-reuse', '256'],
        \ {'out_io': 'null', 'err_io': 'null'})
  echo 'llama-server: ' . job_status(s:llama_job)
endfunction
command! LlamaServer call s:LlamaServer()
command! LlamaServerStop if exists('s:llama_job') | call job_stop(s:llama_job) | endif

function! s:LlamaServerToggle() abort
  if exists('s:llama_job') && job_status(s:llama_job) ==# 'run'
    call job_stop(s:llama_job) | echo 'llama-server: stopped'
  else
    call s:LlamaServer()
  endif
endfunction
nnoremap <silent> <leader>ll :call <SID>LlamaServerToggle()<CR>

" Tab completion settings
set wildmode=list:longest     " Wildcard matches show a list, matching the longest first
set wildignore+=.git,.hg,.svn " Ignore version control repos
set wildignore+=*.6           " Ignore Go compiled files
set wildignore+=*.pyc         " Ignore Python compiled files
set wildignore+=*.swp         " Ignore vim backups

" Reopen at last closed line
au BufReadPost * if line("'\"") > 0 && line("'\"") <= line("$") | exe "normal! g`\"" | endif

" Generate helptags, must be set at end
silent! helptags ALL
set secure
