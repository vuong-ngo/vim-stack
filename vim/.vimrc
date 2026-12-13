" ==============================================================================
" File: .vimrc
" Scope: Standalone Vim 8.2+ configuration without external plugins.
" ==============================================================================

" --- 1. General Settings ---
set nocompatible
filetype plugin indent on
syntax on

let mapleader = " "
let maplocalleader = "\\"

set encoding=utf-8
set fileencoding=utf-8
set hidden
if has('mouse')
    set mouse=a
    if has('mouse_sgr')
        set ttymouse=sgr
    endif
endif
if empty($SSH_CONNECTION)
    set clipboard^=unnamed,unnamedplus
endif
set backspace=indent,eol,start
set history=1000
set updatetime=250
set timeoutlen=300
set ttimeoutlen=10
set nobackup nowritebackup noswapfile
set autoread
set confirm
set nomodeline

if has('persistent_undo')
    if !isdirectory(expand('~/.vim/undodir'))
        call mkdir(expand('~/.vim/undodir'), 'p')
    endif
    set undofile
    set undodir=~/.vim/undodir
endif

if executable('rg')
    set grepprg=rg\ --vimgrep\ --smart-case
    set grepformat=%f:%l:%c:%m
endif


" --- 2. UI & Highlights (Catppuccin Mocha palette, transparent background) ---
set number
set cursorline
set showcmd
set noshowmode
set laststatus=2
set showtabline=2
set title
set scrolloff=8
set sidescrolloff=8
set wildmenu
set wildmode=longest:full,full
set path+=**
set wildignore+=*/.git/*,*/node_modules/*
" Explicit stl/stlnc spaces prevent '^'/'=' fill chars when StatusLine uses bg=NONE
set fillchars=eob:\ ,vert:\|,stl:\ ,stlnc:\ 
set list
set listchars=tab:>\ ,trail:.,extends:>,precedes:<,nbsp:_

if has("patch-8.2.0000") || has("nvim")
    set wildoptions=pum
endif

" Netrw sidebar defaults for :Lexplore / :Lex
let g:netrw_banner = 0
let g:netrw_liststyle = 3
let g:netrw_winsize = 25
let g:netrw_browse_split = 0

set background=dark
if has("termguicolors")
    set termguicolors
endif

" Core editor groups
highlight clear Normal
highlight Normal guibg=NONE ctermbg=NONE guifg=#cdd6f4 ctermfg=253
highlight clear NormalNC
highlight NormalNC guibg=NONE ctermbg=NONE guifg=#a6adc8 ctermfg=248

highlight clear CursorLine
highlight CursorLine term=NONE cterm=NONE gui=NONE guibg=#1e2030 ctermbg=235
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

" Window separators & popups
highlight clear VertSplit
highlight VertSplit term=NONE cterm=NONE gui=NONE guifg=#6c7086 guibg=NONE ctermfg=243 ctermbg=NONE

highlight clear Pmenu
highlight Pmenu term=NONE cterm=NONE gui=NONE guibg=NONE ctermbg=NONE guifg=#cdd6f4 ctermfg=253
highlight clear PmenuSel
highlight PmenuSel term=bold cterm=bold gui=bold guibg=#1e2030 ctermbg=235 guifg=#cdd6f4 ctermfg=253
highlight clear PmenuSbar
highlight PmenuSbar term=NONE cterm=NONE gui=NONE guibg=NONE ctermbg=NONE
highlight clear PmenuThumb
highlight PmenuThumb term=NONE cterm=NONE gui=NONE guibg=#6c7086 ctermbg=243
highlight clear WildMenu
highlight WildMenu term=bold cterm=bold gui=bold guibg=#1e2030 ctermbg=235 guifg=#cdd6f4 ctermfg=253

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

" Statusline highlight groups
highlight clear StatusLine
highlight StatusLine term=NONE cterm=NONE gui=NONE guibg=NONE ctermbg=NONE guifg=#a6adc8 ctermfg=248
highlight clear StatusLineNC
highlight StatusLineNC term=NONE cterm=NONE gui=NONE guibg=NONE ctermbg=NONE guifg=#6c7086 ctermfg=243
highlight StlDiv         guibg=NONE ctermbg=NONE guifg=#6c7086 ctermfg=243 gui=NONE cterm=NONE
highlight StlModeNormal  guibg=NONE ctermbg=NONE guifg=#89b4fa ctermfg=111 gui=bold cterm=bold
highlight StlModeInsert  guibg=NONE ctermbg=NONE guifg=#a6e3a1 ctermfg=150 gui=bold cterm=bold
highlight StlModeVisual  guibg=NONE ctermbg=NONE guifg=#cba6f7 ctermfg=183 gui=bold cterm=bold
highlight StlModeReplace guibg=NONE ctermbg=NONE guifg=#f38ba8 ctermfg=211 gui=bold cterm=bold
highlight StlModeCommand guibg=NONE ctermbg=NONE guifg=#f9e2af ctermfg=223 gui=bold cterm=bold
highlight StlModeTerm    guibg=NONE ctermbg=NONE guifg=#94e2d5 ctermfg=115 gui=bold cterm=bold
highlight StlFile        guibg=NONE ctermbg=NONE guifg=#cdd6f4 ctermfg=253 gui=bold cterm=bold
highlight StlMod         guibg=NONE ctermbg=NONE guifg=#f9e2af ctermfg=223 gui=bold cterm=bold
highlight StlRo          guibg=NONE ctermbg=NONE guifg=#f38ba8 ctermfg=211 gui=NONE cterm=NONE
highlight StlFt          guibg=NONE ctermbg=NONE guifg=#89b4fa ctermfg=111 gui=NONE cterm=NONE
highlight StlMeta        guibg=NONE ctermbg=NONE guifg=#6c7086 ctermfg=243 gui=NONE cterm=NONE
highlight StlMetaWarn    guibg=NONE ctermbg=NONE guifg=#fab387 ctermfg=216 gui=bold cterm=bold
highlight StlPos         guibg=NONE ctermbg=NONE guifg=#cdd6f4 ctermfg=253 gui=bold cterm=bold

" Tabline highlight groups
highlight clear TabLineFill
highlight TabLineFill   term=NONE cterm=NONE gui=NONE guibg=NONE ctermbg=NONE guifg=NONE ctermfg=NONE
highlight clear TabLine
highlight TabLine       term=NONE cterm=NONE gui=NONE guibg=NONE ctermbg=NONE guifg=#6c7086 ctermfg=243
highlight clear TabLineSel
highlight TabLineSel    term=bold cterm=bold gui=bold guibg=NONE ctermbg=NONE guifg=#cdd6f4 ctermfg=253
highlight TabLineIdx    term=NONE cterm=NONE gui=NONE guibg=NONE ctermbg=NONE guifg=#585b70 ctermfg=240
highlight TabLineIdxSel term=bold cterm=bold gui=bold guibg=NONE ctermbg=NONE guifg=#89b4fa ctermfg=111
highlight TabLineMod    term=bold cterm=bold gui=bold guibg=NONE ctermbg=NONE guifg=#fab387 ctermfg=216
highlight TabLineModSel term=bold cterm=bold gui=bold guibg=NONE ctermbg=NONE guifg=#f9e2af ctermfg=223
highlight TabLineCount  term=NONE cterm=NONE gui=NONE guibg=NONE ctermbg=NONE guifg=#a6adc8 ctermfg=248

" Syntax groups
highlight Comment        guifg=#9399b2 ctermfg=247 gui=italic cterm=italic
highlight SpecialComment guifg=#9399b2 ctermfg=247 gui=italic cterm=italic
highlight Constant       guifg=#fab387 ctermfg=216
highlight String         guifg=#a6e3a1 ctermfg=150
highlight Character      guifg=#a6e3a1 ctermfg=150
highlight Number         guifg=#fab387 ctermfg=216
highlight Boolean        guifg=#fab387 ctermfg=216
highlight Float          guifg=#fab387 ctermfg=216
highlight Identifier     guifg=#cdd6f4 ctermfg=253
highlight Function       guifg=#89dceb ctermfg=117 gui=bold cterm=bold
highlight Statement      guifg=#cba6f7 ctermfg=183 gui=bold cterm=bold
highlight Conditional    guifg=#cba6f7 ctermfg=183 gui=bold cterm=bold
highlight Repeat         guifg=#cba6f7 ctermfg=183 gui=bold cterm=bold
highlight Label          guifg=#cba6f7 ctermfg=183
highlight Operator       guifg=#94e2d5 ctermfg=115
highlight Keyword        guifg=#cba6f7 ctermfg=183 gui=bold cterm=bold
highlight Exception      guifg=#cba6f7 ctermfg=183
highlight PreProc        guifg=#f5c2e7 ctermfg=218
highlight Include        guifg=#f5c2e7 ctermfg=218
highlight Define         guifg=#f5c2e7 ctermfg=218
highlight Macro          guifg=#f5c2e7 ctermfg=218
highlight PreCondit      guifg=#f5c2e7 ctermfg=218
highlight Type           guifg=#f9e2af ctermfg=223 gui=bold cterm=bold
highlight StorageClass   guifg=#f9e2af ctermfg=223
highlight Structure      guifg=#f9e2af ctermfg=223
highlight Typedef        guifg=#f9e2af ctermfg=223
highlight Special        guifg=#f2cdcd ctermfg=224
highlight SpecialChar    guifg=#f2cdcd ctermfg=224
highlight Delimiter      guifg=#94e2d5 ctermfg=115
highlight Todo           guifg=#f9e2af guibg=#363a4f ctermfg=223 ctermbg=238 gui=bold,italic cterm=bold
highlight WarningMsg     guifg=#f9e2af guibg=NONE ctermfg=223 ctermbg=NONE
highlight ErrorMsg       guifg=#f38ba8 guibg=NONE ctermfg=211 ctermbg=NONE
highlight Title          guifg=#89dceb ctermfg=117 gui=bold cterm=bold
highlight DiffAdd        guifg=#a6e3a1 guibg=#233b32 ctermfg=150 ctermbg=236
highlight DiffChange     guifg=#f9e2af guibg=#383226 ctermfg=223 ctermbg=236
highlight DiffDelete     guifg=#f38ba8 guibg=#3e252e ctermfg=211 ctermbg=236 gui=NONE
highlight DiffText       guifg=#fab387 guibg=#453526 ctermfg=216 ctermbg=237 gui=bold


" --- 3. Statusline ---
function! s:ModeInfo(winwidth) abort
    let l:m = mode()
    let l:map = {
        \ 'n':  ['NORMAL',   'N',  'StlModeNormal'],
        \ 'no': ['NORMAL',   'N',  'StlModeNormal'],
        \ 'i':  ['INSERT',   'I',  'StlModeInsert'],
        \ 'ic': ['INSERT',   'I',  'StlModeInsert'],
        \ 'v':  ['VISUAL',   'V',  'StlModeVisual'],
        \ 'V':  ['V-LINE',   'VL', 'StlModeVisual'],
        \ "\<C-v>": ['V-BLK', 'VB', 'StlModeVisual'],
        \ 's':  ['SELECT',   'S',  'StlModeVisual'],
        \ 'S':  ['S-LINE',   'SL', 'StlModeVisual'],
        \ 'R':  ['REPLACE',  'R',  'StlModeReplace'],
        \ 'c':  ['COMMAND',  'C',  'StlModeCommand'],
        \ 't':  ['TERMINAL', 'T',  'StlModeTerm'],
        \ }
    let l:info = get(l:map, l:m, get(l:map, l:m[0], ['NORMAL', 'N', 'StlModeNormal']))
    let l:label = a:winwidth < 70 ? l:info[1] : l:info[0]
    return [l:label, l:info[2]]
endfunction

function! RenderStatusLine() abort
    let l:winid = get(g:, 'statusline_winid', win_getid())
    let l:active = (l:winid == win_getid())
    let l:w = winwidth(win_id2win(l:winid))
    let l:buf = winbufnr(win_id2win(l:winid))

    let l:path = bufname(l:buf)
    let l:fname = empty(l:path) ? '[No Name]' : (l:w < 85 ? fnamemodify(l:path, ':t') : fnamemodify(l:path, ':~:.'))
    let l:fname = substitute(l:fname, '%', '%%', 'g')
    let l:mod = getbufvar(l:buf, '&modified')
    let l:ro = empty(getbufvar(l:buf, '&buftype')) && (getbufvar(l:buf, '&readonly') || !getbufvar(l:buf, '&modifiable'))

    if !l:active
        let l:nc = ' ' . l:fname . (l:mod ? ' *' : '') . (l:ro ? ' [RO]' : '')
        return '%#StatusLineNC#' . l:nc . '%<%=' . '%l:%c '
    endif

    let l:div = ' %#StlDiv#| '
    let [l:mlabel, l:mhl] = s:ModeInfo(l:w)

    " Left: mode | file + flags (%< ensures truncation cuts long paths instead of the mode)
    let l:out = ' %#' . l:mhl . '#' . l:mlabel . l:div
    let l:out .= '%#StlFile#' . l:fname
    if l:mod
        let l:out .= '%#StlMod# *'
    endif
    if l:ro
        let l:out .= '%#StlRo# [RO]'
    endif
    let l:out .= '%<%='

    " Right: filetype | encoding/EOL | cursor position
    let l:right = []
    let l:ft = getbufvar(l:buf, '&filetype')
    if !empty(l:ft)
        call add(l:right, '%#StlFt#' . l:ft)
    endif

    let l:enc = toupper(empty(getbufvar(l:buf, '&fileencoding')) ? &encoding : getbufvar(l:buf, '&fileencoding'))
    let l:ff_raw = getbufvar(l:buf, '&fileformat')
    let l:ff = l:ff_raw ==# 'unix' ? 'LF' : (l:ff_raw ==# 'dos' ? 'CRLF' : 'CR')
    if l:enc !=# 'UTF-8' || l:ff !=# 'LF'
        call add(l:right, '%#StlMetaWarn#' . l:enc . ' ' . l:ff)
    elseif l:w >= 95
        call add(l:right, '%#StlMeta#' . l:enc . ' ' . l:ff)
    endif

    if l:w < 70
        call add(l:right, '%#StlPos#%l:%c ')
    else
        call add(l:right, '%#StlMeta#Ln %#StlPos#%l%#StlMeta#, Col %#StlPos#%c ')
    endif

    return l:out . join(l:right, l:div)
endfunction

set statusline=%!RenderStatusLine()


" --- 4. Buffer Tabline ---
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
    if empty(l:bufs)
        return '%#TabLineFill#'
    endif
    let l:cur = bufnr('%')
    let l:line = '%#TabLineFill# '
    let l:tab_idx = 1
    let l:cur_pos = 1
    let l:has_click = has('statusline_click')

    for l:b in l:bufs
        let l:name = fnamemodify(bufname(l:b), ':t')
        let l:name = empty(l:name) ? '[No Name]' : substitute(l:name, '%', '%%', 'g')
        let l:is_mod = getbufvar(l:b, '&modified')
        let l:click_start = l:has_click ? ('%' . l:b . '[BufferTabClick]') : ''
        let l:click_end = l:has_click ? '%[]' : ''

        if l:b == l:cur
            let l:cur_pos = l:tab_idx
            let l:line .= l:click_start . '%#TabLineIdxSel#' . l:tab_idx . ' %#TabLineSel#' . l:name
            if l:is_mod
                let l:line .= '%#TabLineModSel#*'
            endif
        else
            let l:line .= l:click_start . '%#TabLineIdx#' . l:tab_idx . ' %#TabLine#' . l:name
            if l:is_mod
                let l:line .= '%#TabLineMod#*'
            endif
        endif
        let l:line .= '%#TabLineFill#   ' . l:click_end
        let l:tab_idx += 1
    endfor

    let l:right = len(l:bufs) > 1 ? ('%#TabLineCount#' . l:cur_pos . '/' . len(l:bufs) . ' ') : ''
    return l:line . '%#TabLineFill#%=' . l:right
endfunction

set tabline=%!BufferTabLine()


" --- 5. Indentation & Wrapping ---
set expandtab
set tabstop=4
set shiftwidth=4
set softtabstop=4
set shiftround
set autoindent
set smartindent
set wrap
set linebreak


" --- 6. Autocommands ---
augroup VimCoreAutocmds
    autocmd!
    " Default 4-space indentation except Makefiles
    autocmd FileType * if &filetype !=# 'make' | setlocal tabstop=4 shiftwidth=4 softtabstop=4 expandtab | endif
    " Do not insert comment leaders automatically on o / O
    autocmd FileType * setlocal formatoptions-=r formatoptions-=o
    " Keep wide Markdown tables unwrapped
    autocmd FileType markdown setlocal nowrap
    " Check for external file modifications on focus/enter/idle
    autocmd FocusGained,BufEnter,CursorHold * if getcmdwintype() ==# '' && &buftype !=# 'nofile' | silent! checktime | endif
    " Restore last cursor position on buffer read (excluding git commit/rebase)
    autocmd BufReadPost * if empty(&buftype) && index(['gitcommit', 'gitrebase'], &filetype) < 0 && line("'\"") > 0 && line("'\"") <= line('$') | execute 'normal! g`"' | endif
    " Rebalance splits on terminal resize
    autocmd VimResized * silent! tabdo wincmd =
    " Create missing parent directories before write
    autocmd BufWritePre * if expand('<afile>') !~# '^\a\+://' | call mkdir(expand('<afile>:p:h'), 'p') | endif
    " Close help and quickfix buffers with q or <Esc>
    autocmd FileType help,qf setlocal nobuflisted | nnoremap <buffer><silent> q :close<CR> | nnoremap <buffer><silent> <Esc> :close<CR>
augroup END


" --- 7. Search ---
set ignorecase
set smartcase
set hlsearch
set incsearch


" --- 8. Splits, Tmux Navigation & Keymaps ---
set splitbelow
set splitright

nnoremap <silent> <Esc> :nohlsearch<CR>
xnoremap <silent> < <gv
xnoremap <silent> > >gv

" Cross from Vim splits into neighboring Tmux panes via Ctrl+w h/j/k/l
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

" Buffer navigation (H / L and <leader>1..9)
function! SmartBufferNext() abort
    let l:bufs = s:GetValidBuffers()
    if len(l:bufs) <= 1
        return
    endif
    let l:idx = index(l:bufs, bufnr('%'))
    execute 'buffer ' . (l:idx < 0 ? l:bufs[0] : l:bufs[(l:idx + 1) % len(l:bufs)])
endfunction

function! SmartBufferPrev() abort
    let l:bufs = s:GetValidBuffers()
    if len(l:bufs) <= 1
        return
    endif
    let l:idx = index(l:bufs, bufnr('%'))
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

" Quickfix navigation
nnoremap <silent> [q :cprev<CR>
nnoremap <silent> ]q :cnext<CR>
nnoremap <silent> <leader>qo :copen<CR>
nnoremap <silent> <leader>qc :cclose<CR>

" Exit terminal mode
if has('terminal')
    tnoremap <Esc><Esc> <C-\><C-n>
endif

" Re-indent whole file while preserving view (<leader>cf)
function! FormatDocumentNative() abort
    let l:view = winsaveview()
    silent keepjumps normal! gg=G
    call winrestview(l:view)
endfunction
nnoremap <silent> <leader>cf :call FormatDocumentNative()<CR>


" --- 9. Native Line/Block Commenting (gcc / gc) ---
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
