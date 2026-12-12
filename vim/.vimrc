" ================================================
" Script: .vimrc
" Description: Minimal zero-plugin Vim configuration with Catppuccin Mocha transparent styling, Tmux Ctrl+w hjkl bridge, native commenting, and Neovim keybind parity.
" ================================================

" --- 1. GENERAL SETTINGS ---
set nocompatible
filetype plugin indent on
syntax on

let mapleader = " "
let maplocalleader = "\\"

set encoding=utf-8
set fileencoding=utf-8
set hidden                      " Allow buffer switching without saving
if has('mouse')
    set mouse=a                 " Enable mouse support in all modes
    if has('mouse_sgr')
        set ttymouse=sgr        " Fix mouse clicks in modern terminals & tmux
    endif
endif
if empty($SSH_CONNECTION)
    set clipboard^=unnamed,unnamedplus " Sync with system clipboard locally
endif
set backspace=indent,eol,start  " Make backspace behave naturally
set history=1000                " Store command history
set updatetime=250              " Faster CursorHold / update response
set timeoutlen=300              " Fast leader key timeout
set ttimeoutlen=10              " Instantaneous <Esc> in terminal Vim
set nobackup nowritebackup noswapfile
set autoread                    " Auto-reload files changed outside Vim
set confirm                     " Confirm dialog before closing modified files
set nomodeline                  " Prevent E518 errors on text matching vi:/vim:

if has('persistent_undo')
    if !isdirectory(expand('~/.vim/undodir'))
        call mkdir(expand('~/.vim/undodir'), 'p')
    endif
    set undofile
    set undodir=~/.vim/undodir
endif

" Use ripgrep for :grep when available
if executable('rg')
    set grepprg=rg\ --vimgrep\ --smart-case
    set grepformat=%f:%l:%c:%m
endif


" --- 2. UI & APPEARANCE (100% Transparent Catppuccin Mocha, Synced with Neovim & Tmux) ---
set number                      " Show absolute line numbers
set cursorline                  " Highlight active line
set showcmd                     " Show partial command in bottom bar
set noshowmode                  " Mode is displayed cleanly in statusline
set laststatus=2                " Always display statusline
set showtabline=2               " Always display tabline (buffer tabs)
set title                       " Set terminal title
set scrolloff=8                 " Keep 8 lines visible above/below cursor
set sidescrolloff=8
set wildmenu                    " Visual completion popup for command mode
set wildmode=longest:full,full
set path+=**                    " Allow :find to search subdirectories recursively
set wildignore+=*/.git/*,*/node_modules/*
set fillchars=eob:\ ,vert:│
set list
set listchars=tab:▸\ ,trail:·,extends:❯,precedes:❮,nbsp:␣

if has("patch-8.2.0000") || has("nvim")
    set wildoptions=pum
endif

" Clean Netrw sidebar defaults for :Lexplore / :Lex
let g:netrw_banner = 0
let g:netrw_liststyle = 3
let g:netrw_winsize = 25
let g:netrw_browse_split = 0

set background=dark

if has("termguicolors")
    set termguicolors
endif

" --- Transparent Background & Catppuccin Mocha Palette ---
highlight clear Normal
highlight Normal guibg=NONE ctermbg=NONE guifg=#cdd6f4 ctermfg=253
highlight clear NormalNC
highlight NormalNC guibg=NONE ctermbg=NONE guifg=#a6adc8 ctermfg=248

" --- Active Line (CursorLine): Soft Translucent Gray Veil ---
highlight clear CursorLine
highlight CursorLine term=NONE cterm=NONE gui=NONE guibg=#222222 ctermbg=235
highlight clear CursorLineNr
highlight CursorLineNr term=bold cterm=bold gui=bold guifg=#cdd6f4 ctermfg=254 guibg=NONE ctermbg=NONE

highlight clear LineNr
highlight LineNr term=NONE cterm=NONE gui=NONE guifg=#6c7086 ctermfg=243 guibg=NONE ctermbg=NONE

highlight clear Visual
highlight Visual term=NONE cterm=NONE gui=NONE guibg=#363a4f ctermbg=238

highlight clear Search
highlight Search term=NONE cterm=NONE gui=NONE guibg=#45475a guifg=#f9e2af ctermbg=239 ctermfg=223
highlight clear IncSearch
highlight IncSearch term=NONE cterm=NONE gui=NONE guibg=#94e2d5 guifg=#181825 ctermbg=115 ctermfg=234

" --- Statusline (100% Transparent Catppuccin Mocha, Synced with Neovim Lualine) ---
highlight clear StatusLine
highlight StatusLine term=NONE cterm=NONE gui=NONE guibg=NONE ctermbg=NONE guifg=#cdd6f4 ctermfg=253
highlight clear StatusLineNC
highlight StatusLineNC term=NONE cterm=NONE gui=NONE guibg=NONE ctermbg=NONE guifg=#585b70 ctermfg=240
highlight User1 guibg=NONE ctermbg=NONE guifg=#cdd6f4 ctermfg=253 gui=bold cterm=bold
highlight User2 guibg=NONE ctermbg=NONE guifg=#fab387 ctermfg=216 gui=bold cterm=bold
highlight User3 guibg=NONE ctermbg=NONE guifg=#89b4fa ctermfg=111 gui=NONE cterm=NONE
highlight User4 guibg=NONE ctermbg=NONE guifg=#6c7086 ctermfg=243 gui=NONE cterm=NONE
highlight User5 guibg=NONE ctermbg=NONE guifg=#a6adc8 ctermfg=248 gui=NONE cterm=NONE

" --- Split Windows & Separators ---
highlight clear VertSplit
highlight VertSplit term=NONE cterm=NONE gui=NONE guifg=#313244 guibg=NONE ctermfg=236 ctermbg=NONE

" --- Popup Menu (100% Transparent Pmenu) ---
highlight clear Pmenu
highlight Pmenu term=NONE cterm=NONE gui=NONE guibg=NONE ctermbg=NONE guifg=#cdd6f4 ctermfg=253
highlight clear PmenuSel
highlight PmenuSel term=bold cterm=bold gui=bold guibg=#313244 ctermbg=238 guifg=#cdd6f4 ctermfg=253
highlight clear PmenuSbar
highlight PmenuSbar term=NONE cterm=NONE gui=NONE guibg=NONE ctermbg=NONE
highlight clear PmenuThumb
highlight PmenuThumb term=NONE cterm=NONE gui=NONE guibg=#45475a ctermbg=238
highlight clear WildMenu
highlight WildMenu term=bold cterm=bold gui=bold guibg=#313244 ctermbg=238 guifg=#cdd6f4 ctermfg=253

highlight clear MatchParen
highlight MatchParen term=bold cterm=bold gui=bold guibg=#45475a guifg=#89dceb ctermbg=239 ctermfg=117
highlight clear SignColumn
highlight SignColumn term=NONE cterm=NONE gui=NONE guibg=NONE ctermbg=NONE guifg=#6c7086 ctermfg=243
highlight clear FoldColumn
highlight FoldColumn term=NONE cterm=NONE gui=NONE guibg=NONE ctermbg=NONE guifg=#6c7086 ctermfg=243
highlight clear Folded
highlight Folded term=NONE cterm=NONE gui=italic guibg=#24273a ctermbg=235 guifg=#9399b2 ctermfg=247
highlight clear NonText
highlight NonText term=NONE cterm=NONE gui=NONE guibg=NONE ctermbg=NONE guifg=#45475a ctermfg=238
highlight clear EndOfBuffer
highlight EndOfBuffer term=NONE cterm=NONE gui=NONE guibg=NONE ctermbg=NONE guifg=#45475a ctermfg=238
highlight clear SpecialKey
highlight SpecialKey term=NONE cterm=NONE gui=NONE guibg=NONE ctermbg=NONE guifg=#585b70 ctermfg=240

" --- Top Buffer Tabline (100% Transparent Catppuccin Mocha, Underline Active Tab) ---
highlight clear TabLine
highlight TabLine term=NONE cterm=NONE gui=NONE guibg=NONE ctermbg=NONE guifg=#6c7086 ctermfg=243
highlight clear TabLineSel
highlight TabLineSel term=bold,underline cterm=bold,underline gui=bold,underline guibg=NONE ctermbg=NONE guifg=#cdd6f4 ctermfg=253
highlight clear TabLineIdx
highlight TabLineIdx term=NONE cterm=NONE gui=NONE guibg=NONE ctermbg=NONE guifg=#585b70 ctermfg=240
highlight clear TabLineIdxSel
highlight TabLineIdxSel term=bold,underline cterm=bold,underline gui=bold,underline guibg=NONE ctermbg=NONE guifg=#89b4fa ctermfg=111
highlight clear TabLineFill
highlight TabLineFill term=NONE cterm=NONE gui=NONE guibg=NONE ctermbg=NONE guifg=NONE ctermfg=NONE
highlight clear TabLineMod
highlight TabLineMod term=bold cterm=bold gui=bold guibg=NONE ctermbg=NONE guifg=#fab387 ctermfg=216
highlight clear TabLineModSel
highlight TabLineModSel term=bold,underline cterm=bold,underline gui=bold,underline guibg=NONE ctermbg=NONE guifg=#f9e2af ctermfg=223

" --- Syntax Highlighting (Catppuccin Mocha Pastel) ---
highlight Comment guifg=#9399b2 ctermfg=247 gui=italic cterm=italic
highlight SpecialComment guifg=#9399b2 ctermfg=247 gui=italic cterm=italic
highlight Constant guifg=#fab387 ctermfg=216
highlight String guifg=#a6e3a1 ctermfg=150
highlight Character guifg=#a6e3a1 ctermfg=150
highlight Number guifg=#fab387 ctermfg=216
highlight Boolean guifg=#fab387 ctermfg=216
highlight Float guifg=#fab387 ctermfg=216
highlight Identifier guifg=#cdd6f4 ctermfg=253
highlight Function guifg=#89dceb ctermfg=117 gui=bold cterm=bold
highlight Statement guifg=#cba6f7 ctermfg=183 gui=bold cterm=bold
highlight Conditional guifg=#cba6f7 ctermfg=183 gui=bold cterm=bold
highlight Repeat guifg=#cba6f7 ctermfg=183 gui=bold cterm=bold
highlight Label guifg=#cba6f7 ctermfg=183
highlight Operator guifg=#94e2d5 ctermfg=115
highlight Keyword guifg=#cba6f7 ctermfg=183 gui=bold cterm=bold
highlight Exception guifg=#cba6f7 ctermfg=183
highlight PreProc guifg=#f5c2e7 ctermfg=218
highlight Include guifg=#f5c2e7 ctermfg=218
highlight Define guifg=#f5c2e7 ctermfg=218
highlight Macro guifg=#f5c2e7 ctermfg=218
highlight PreCondit guifg=#f5c2e7 ctermfg=218
highlight Type guifg=#f9e2af ctermfg=223 gui=bold cterm=bold
highlight StorageClass guifg=#f9e2af ctermfg=223
highlight Structure guifg=#f9e2af ctermfg=223
highlight Typedef guifg=#f9e2af ctermfg=223
highlight Special guifg=#f2cdcd ctermfg=224
highlight SpecialChar guifg=#f2cdcd ctermfg=224
highlight Delimiter guifg=#94e2d5 ctermfg=115
highlight Todo guifg=#f9e2af guibg=#363a4f ctermfg=223 ctermbg=238 gui=bold,italic cterm=bold
highlight WarningMsg guifg=#f9e2af guibg=NONE ctermfg=223 ctermbg=NONE
highlight ErrorMsg guifg=#f38ba8 guibg=NONE ctermfg=211 ctermbg=NONE
highlight Title guifg=#89dceb ctermfg=117 gui=bold cterm=bold
highlight DiffAdd guifg=#a6e3a1 guibg=#233b32 ctermfg=150 ctermbg=236
highlight DiffChange guifg=#f9e2af guibg=#383226 ctermfg=223 ctermbg=236
highlight DiffDelete guifg=#f38ba8 guibg=#3e252e ctermfg=211 ctermbg=236 gui=NONE
highlight DiffText guifg=#fab387 guibg=#453526 ctermfg=216 ctermbg=237 gui=bold

" --- Statusline (Transparent, Clear Mode, Full Info, Unsaved 'o') ---
function! StatusLineMode() abort
    let l:m = mode()
    if l:m ==# 'n'
        return 'NORMAL'
    elseif l:m ==# 'i'
        return 'INSERT'
    elseif l:m ==# 'v' || l:m ==# 'V' || l:m ==# "\<C-v>"
        return 'VISUAL'
    elseif l:m ==# 'R'
        return 'REPLACE'
    elseif l:m ==# 'c'
        return 'COMMAND'
    elseif l:m ==# 't'
        return 'TERMINAL'
    endif
    return toupper(l:m)
endfunction

set statusline=
set statusline+=\ %3*%{StatusLineMode()}%*
set statusline+=\ \ %1*%f%*
set statusline+=%2*%{&modified?'\ o':''}%{&readonly?'\ ro':''}%*
set statusline+=%=
set statusline+=%3*%{empty(&filetype)?'':&filetype}%*
set statusline+=\ \ %4*%{toupper(empty(&fileencoding)?&encoding:&fileencoding)}\ %{&fileformat==#'unix'?'LF':(&fileformat==#'dos'?'CRLF':'CR')}%*
set statusline+=\ \ %5*%p%%%*
set statusline+=\ \ %1*%l:%c%*\ 

" --- Buffer Tabline (Zero Plugins, 100% Transparent Catppuccin Mocha) ---
function! s:GetValidBuffers() abort
    let l:bufs = []
    for l:b in range(1, bufnr('$'))
        let l:name = bufname(l:b)
        let l:ft = getbufvar(l:b, '&filetype')
        let l:bt = getbufvar(l:b, '&buftype')
        if buflisted(l:b) && l:bt ==# '' && l:ft !=# 'netrw' && l:ft !=# 'qf' && l:ft !=# 'help' && !isdirectory(l:name)
            call add(l:bufs, l:b)
        endif
    endfor
    return l:bufs
endfunction

function! BufferTabClick(info) abort
    let l:b = get(a:info, 'minwid', 0)
    if l:b > 0 && buflisted(l:b)
        execute 'buffer ' . l:b
    endif
    return 1
endfunction

function! BufferTabLine() abort
    let l:bufs = s:GetValidBuffers()
    let l:cur = bufnr('%')
    let l:line = ' '
    let l:tab_idx = 1
    let l:has_click = has('statusline_click')

    for l:b in l:bufs
        let l:name = fnamemodify(bufname(l:b), ':t')
        if empty(l:name)
            let l:name = '[No Name]'
        else
            let l:name = substitute(l:name, '%', '%%', 'g')
        endif
        let l:is_mod = getbufvar(l:b, '&modified')
        let l:click_start = l:has_click ? ('%' . l:b . '[BufferTabClick]') : ''
        let l:click_end = l:has_click ? '%[]' : ''

        if l:b == l:cur
            let l:line .= l:click_start . '%#TabLineIdxSel#' . l:tab_idx . ' %#TabLineSel#' . l:name
            if l:is_mod
                let l:line .= '%#TabLineModSel# o'
            endif
            let l:line .= '%#TabLineFill#   ' . l:click_end
        else
            let l:line .= l:click_start . '%#TabLineIdx#' . l:tab_idx . ' %#TabLine#' . l:name
            if l:is_mod
                let l:line .= '%#TabLineMod# o'
            endif
            let l:line .= '%#TabLineFill#   ' . l:click_end
        endif
        let l:tab_idx += 1
    endfor

    let l:line .= '%#TabLineFill#%='
    return l:line
endfunction

set tabline=%!BufferTabLine()


" --- 3. INDENTATION & WRAPPING ---
set expandtab                   " Convert tabs to spaces
set tabstop=4                   " 1 tab = 4 spaces
set shiftwidth=4                " Indent width = 4 spaces
set softtabstop=4               " 4 spaces for backspace/tab
set shiftround                  " Round indent to multiple of shiftwidth
set autoindent                  " Copy indent from current line
set smartindent                 " Smart indenting for code
set wrap                        " Wrap long lines
set linebreak                   " Wrap lines at convenient points (words)


" --- 4. AUTOCOMMANDS (Synced with Neovim autocmds.lua) ---
augroup VimCoreErgonomics
    autocmd!
    " Enforce 4-space tab indentation (except Makefiles)
    autocmd FileType * if &filetype !=# 'make' | setlocal tabstop=4 shiftwidth=4 softtabstop=4 expandtab | endif
    " Disable auto-comment leader on o / O
    autocmd FileType * setlocal formatoptions-=r formatoptions-=o
    " Disable line wrap on Markdown to keep wide tables intact
    autocmd FileType markdown setlocal nowrap
    " Auto-reload files changed outside Vim (safe outside cmdwin)
    autocmd FocusGained,BufEnter,CursorHold * if getcmdwintype() ==# '' && &buftype !=# 'nofile' | silent! checktime | endif
    " Restore last cursor position (exclude git commit/rebase & special buffers)
    autocmd BufReadPost * if empty(&buftype) && index(['gitcommit', 'gitrebase'], &filetype) < 0 && line("'\"") > 0 && line("'\"") <= line('$') | execute 'normal! g`"' | endif
    " Auto-balance splits on terminal / Tmux pane resize
    autocmd VimResized * silent! tabdo wincmd =
    " Auto-create missing parent directories on save
    autocmd BufWritePre * if expand('<afile>') !~# '^\a\+://' | call mkdir(expand('<afile>:p:h'), 'p') | endif
    " Close help / quickfix windows cleanly with 'q' or '<Esc>'
    autocmd FileType help,qf setlocal nobuflisted | nnoremap <buffer><silent> q :close<CR> | nnoremap <buffer><silent> <Esc> :close<CR>
augroup END


" --- 5. SEARCH OPTIONS ---
set ignorecase                  " Case-insensitive searching...
set smartcase                   " ...unless search contains capital letters
set hlsearch                    " Highlight search results
set incsearch                   " Search incrementally as characters are typed


" --- 6. SPLITS, TMUX BRIDGE & NAVIGATION ---
set splitbelow                  " Horizontal split opens below
set splitright                  " Vertical split opens right

" Clear Search Highlight
nnoremap <silent> <Esc> :nohlsearch<CR>

" Keep visual selection when indenting / outdenting
xnoremap <silent> < <gv
xnoremap <silent> > >gv

" Seamless Vim <-> Tmux Navigation via Ctrl+w + h/j/k/l (Zero Plugins)
function! s:TmuxNavigate(dir, tmux_flag) abort
    let l:win_before = winnr()
    execute 'wincmd ' . a:dir
    if winnr() == l:win_before && !empty($TMUX)
        call system('tmux select-pane -' . a:tmux_flag)
    endif
endfunction

nnoremap <silent> <C-w>h :call <SID>TmuxNavigate('h', 'L')<CR>
nnoremap <silent> <C-w>j :call <SID>TmuxNavigate('j', 'D')<CR>
nnoremap <silent> <C-w>k :call <SID>TmuxNavigate('k', 'U')<CR>
nnoremap <silent> <C-w>l :call <SID>TmuxNavigate('l', 'R')<CR>

" Buffer Switching (H / L and <leader>1..9 matching Tabline indices)
function! SmartBufferNext() abort
    let l:bufs = s:GetValidBuffers()
    if len(l:bufs) <= 1
        return
    endif
    let l:cur = bufnr('%')
    let l:idx = index(l:bufs, l:cur)
    execute 'buffer ' . (l:idx < 0 ? l:bufs[0] : l:bufs[(l:idx + 1) % len(l:bufs)])
endfunction

function! SmartBufferPrev() abort
    let l:bufs = s:GetValidBuffers()
    if len(l:bufs) <= 1
        return
    endif
    let l:cur = bufnr('%')
    let l:idx = index(l:bufs, l:cur)
    execute 'buffer ' . (l:idx < 0 ? l:bufs[-1] : l:bufs[(l:idx - 1 + len(l:bufs)) % len(l:bufs)])
endfunction

function! SmartBufferGoto(pos) abort
    let l:bufs = s:GetValidBuffers()
    if a:pos >= 1 && a:pos <= len(l:bufs)
        execute 'buffer ' . l:bufs[a:pos - 1]
    endif
endfunction

nnoremap <silent> H :call SmartBufferPrev()<CR>
nnoremap <silent> L :call SmartBufferNext()<CR>
for s:i in range(1, 9)
    execute 'nnoremap <silent> <leader>' . s:i . ' :call SmartBufferGoto(' . s:i . ')<CR>'
endfor

" Quickfix List Navigation
nnoremap <silent> [q :cprev<CR>
nnoremap <silent> ]q :cnext<CR>
nnoremap <silent> <leader>qo :copen<CR>
nnoremap <silent> <leader>qc :cclose<CR>

" Terminal Mode Escape
if has('terminal')
    tnoremap <Esc><Esc> <C-\><C-n>
endif

" Document Formatting (<leader>cf)
function! FormatDocumentNative() abort
    let l:view = winsaveview()
    silent keepjumps normal! gg=G
    call winrestview(l:view)
endfunction
nnoremap <silent> <leader>cf :call FormatDocumentNative()<CR>


" ============================================================
" --- 7. PURE NATIVE CODE COMMENTING (ZERO PLUGINS) ---
" ============================================================
function! ToggleCommentNative() range abort
    let l:comment = '#'
    let l:end_comment = ''
    if index(['c', 'cpp', 'cs', 'java', 'javascript', 'javascriptreact', 'typescript', 'typescriptreact', 'php', 'scss', 'jsonc', 'go', 'rust', 'dart', 'kotlin', 'swift', 'scala'], &filetype) >= 0
        let l:comment = '//'
    elseif index(['lua', 'sql', 'haskell'], &filetype) >= 0
        let l:comment = '--'
    elseif index(['vim'], &filetype) >= 0
        let l:comment = '"'
    elseif index(['html', 'xml'], &filetype) >= 0
        let l:comment = '<!--'
        let l:end_comment = '-->'
    elseif index(['css'], &filetype) >= 0
        let l:comment = '/*'
        let l:end_comment = '*/'
    endif

    for l:i in range(a:firstline, a:lastline)
        let l:line = getline(l:i)
        " Skip blank lines when toggling comments
        if l:line =~# '^\s*$'
            continue
        endif
        if !empty(l:end_comment)
            let l:esc_start = escape(l:comment, '/*-')
            let l:esc_end = escape(l:end_comment, '/*-')
            if l:line =~ '^\s*' . l:esc_start . '.*' . l:esc_end . '\s*$'
                call setline(l:i, substitute(l:line, '^\(\s*\)' . l:esc_start . '\s\?\(.\{-}\)\s\?' . l:esc_end . '\s*$', '\1\2', ''))
            else
                call setline(l:i, substitute(l:line, '^\(\s*\)\(.*\)$', '\1' . l:comment . ' \2 ' . l:end_comment, ''))
            endif
        else
            let l:escaped = escape(l:comment, '/"*-')
            if l:line =~ '^\s*' . l:escaped
                call setline(l:i, substitute(l:line, '^\(\s*\)' . l:escaped . '\s\?', '\1', ''))
            else
                call setline(l:i, substitute(l:line, '^\(\s*\)', '\1' . l:comment . ' ', ''))
            endif
        endif
    endfor
endfunction

nnoremap <silent> gcc :call ToggleCommentNative()<CR>
xnoremap <silent> gc :call ToggleCommentNative()<CR>
