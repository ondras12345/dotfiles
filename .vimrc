" My .vimrc
" Ondřej Sluka https://github.com/ondras12345

if v:progname =~? "evim"
  finish  " bail out
endif

set nocompatible

" Get the defaults that most users want.
source $VIMRUNTIME/defaults.vim

" https://stackoverflow.com/questions/446269/can-i-use-space-as-mapleader-in-vim
nnoremap <SPACE> <Nop>
let mapleader=" "
let maplocalleader = " "

silent! source $HOME/.vim/vimrc-local-pre

" Set plugins_programming to 1 in vimrc-local-pre where needed.
let g:plugins_programming = get(g:, 'plugins_programming', 0)
let g:plugins_yocto = get(g:, 'plugins_yocto', 0)

" Plugins {{{1

if filereadable($HOME . "/.vim/autoload/plug.vim")
    call plug#begin()
    " use :PlugUpgrade to upgrade vim-plug itself
    " :PlugInstall / :PlugUpdate / :PlugClean manage plugins

    Plug 'tpope/vim-fugitive'
    Plug 'tpope/vim-surround'
    Plug 'tpope/vim-repeat'
    Plug 'tpope/vim-eunuch'

    Plug 'airblade/vim-gitgutter'
    Plug 'xxdavid/bez-diakritiky.vim'
    Plug 'vim-airline/vim-airline'
    Plug 'mhinz/vim-startify'

    Plug 'dbmrq/vim-ditto'

    Plug 'img-paste-devs/img-paste.vim'

    Plug 'preservim/vim-markdown'
    Plug 'https://gitlab.com/dbeniamine/todo.txt-vim'

    Plug 'Konfekt/FastFold'

    Plug 'junegunn/vim-easy-align'

    " plugins_programming plugins {{{2
    if (g:plugins_programming)
        Plug 'nvie/vim-flake8'
        Plug 'mattn/emmet-vim'
        Plug 'SirVer/ultisnips'
        Plug 'ap/vim-css-color'

        if v:version < 901
            Plug 'ycm-core/YouCompleteMe', { 'commit': 'b6e8c64' }
        else
            Plug 'ycm-core/YouCompleteMe'
        endif
        "cd ~/.vim/plugged/YouCompleteMe
        "./install.py --clangd-completer --rust-completer --java-completer

        if executable("javac")
            Plug 'puremourning/vimspector'
            " :VimspectorInstall!
            " put config in ~/.vim/ftplubin/java.vim
        endif

        if (g:plugins_yocto)
            Plug 'https://git.yoctoproject.org/git/poky', { 'rtp': 'bitbake/contrib/vim' }
        endif
    endif

    " LaTeX plugins {{{2
    if executable("pdflatex")
        if v:version < 902
            Plug 'lervag/vimtex', { 'commit': '997878de3c0c1a6a73326375744ebc483cb65823' }
        else
            Plug 'lervag/vimtex'
        endif
    endif

    " Color schemes {{{2
    Plug 'dracula/vim'
    Plug 'cormacrelf/vim-colors-github'

    " TODO take a look at these plugins {{{2
    " This plugin causes problems when I open a python file from vim in Git
    " bash on Windows
    "Plug 'dbeniamine/cheat.sh-vim'

    "Plug 'masukomi/vim-markdown-folding'  " folds badly

    " This caused some trouble, but I can't remember what.
    "Plug 'Yggdroot/indentLine'

    " Nice, but Netrw is not all that bad
    "Plug 'vifm/vifm.vim'

    " vim-plug end {{{2
    call plug#end()
endif
" }}}1

" Add optional packages. {{{1
" The matchit plugin makes the % command work better, but it is not backwards
" compatible.
" The ! means the package won't be loaded right away but when plugins are
" loaded during initialization.
if has('syntax') && has('eval')
  packadd! matchit
endif
" }}}1

" GENERAL CONFIG {{{1
set nojoinspaces " french spacing
language en_US.utf8

" Set the command window height to 2 lines, to avoid many cases of having to
" "press <Enter> to continue"
set cmdheight=2

set number  " line numbers

set encoding=utf8

if exists('+colorcolumn')
    set colorcolumn=80,100,120
endif

" Show non-printing characters {{{2
" https://stackoverflow.com/questions/12814647/showing-single-space-invisible-character-in-vim
set list
set listchars=nbsp:␣,trail:•,tab:>▸
",eol:¶,precedes:«,extends:»

" Mouse support {{{2
if has('mouse')
  set mouse=a
endif

" better tab completion {{{2
set wildmode=longest,list,full
set wildmenu
" hide vim backup files
set wildignore+=*~

" Search {{{2
" Smart case search
set ignorecase
set smartcase

" Disable search wrap
" This should make it easier for me to do replace with confirm
set nowrapscan

" search without diacritics match
cnoremap ;d <C-\>e getcmdtype() =~ '[?/]' ? substitute(getcmdline(), '\a', '[[=\0=]]', 'g'): getcmdline()<CR>

" backup & undofile {{{2
if has("vms")
  set nobackup  " do not keep a backup file, use versions instead
else
  set backup  " keep a backup file (restore to previous version)
  if has('persistent_undo')
    set undofile  " keep an undo file (undo changes after closing)
  endif
endif

" hlsearch if available {{{2
if &t_Co > 2 || has("gui_running")
  " Switch on highlighting the last used search pattern.
  set hlsearch
endif

" Indentation settings {{{2
" Use 4 spaces instead of tabs.
" Do not change 'tabstop' from its default value of 8 with this setup.
" set tabstop=4
set shiftwidth=4
set softtabstop=4
set expandtab " disable me if you want hard tabs
set smarttab

" Block cursor in normal mode {{{2
if !has("gui_running")
    " Originally added because of git bash, but it also appears to work on linux
    " It uses xterm escape sequences
    " https://invisible-island.net/xterm/ctlseqs/ctlseqs.html
    " https://superuser.com/questions/634326/how-can-i-get-a-block-cursor-in-vim-in-the-cygwin-terminal
    " Use "\e[2 q" instead of "\e[1 q" for non-blinking block cursor
    " Use "\e[6 q" instead of "\e[5 q" for non-blinking bar cursor
    let &t_ti.="\e[2 q"
    let &t_SI.="\e[6 q"
    let &t_EI.="\e[2 q"
    let &t_te.="\e[0 q"
else
    set guicursor+=n:blinkon0
endif

" Man pages {{{2
runtime ftplugin/man.vim
set keywordprg=:Man

" Disable vimHints {{{2
" You discovered the command-line window! You can close it with ":q".
silent! au! vimHints
" GENERAL CONFIG }}}1

" Longer command history {{{2
set history=10000

" Workarounds {{{1
" dracula {{{2
" listchars were pink. This needs to be done before setting colorscheme.
" https://github.com/dracula/vim/pull/252
augroup dracula_customization
    au!
    autocmd ColorScheme dracula hi! link SpecialKey DraculaSubtle
augroup END
" Workarounds }}}1

" GUI settings {{{
if has("gui_running")
    set guioptions-=T  " hide the toolbar
    "set viminfofile=$HOME/.viminfo  " share .viminfo
    set guifont=Ubuntu\ Mono\ 11

    " Open on the left half of the screen
    set lines=84 columns=157
    winpos 0 0
    color dracula
endif
" }}}

" Terminal settings {{{
if $COLORTERM == 'truecolor'
    set termguicolors

    " underline misspelled words
    let &t_Cs = "\e[4:3m"
    let &t_Ce = "\e[4:0m"
    autocmd ColorScheme * highlight SpellBad cterm=undercurl ctermbg=None

    color dracula
endif
" }}}

" Autocmds {{{1
augroup vimrcEx
  au!

  " spell & textwidth in markdown & text {{{2
  autocmd FileType markdown,text
    \ setlocal textwidth=78 |
    \ setlocal spell |
    \ setlocal spelllang=en,cs,csa

  " Ceske uvozovky (UTF-8) {{{2
  "autocmd FileType markdown,text
  "  \ imap <buffer> "" „|
  "  \ imap <buffer> """ “

  " spell in LaTeX {{{2
  autocmd FileType tex,noweb
    \ setlocal spell |
    \ setlocal spelllang=cs

  " spell in gitcommit {{{2
  au FileType gitcommit
    \ setlocal spell |
    \ setlocal spelllang=en

  " Python {{{2
  " https://realpython.com/vim-and-python-a-match-made-in-heaven/
  " TODO use FileType instead ?
  au BufNewFile,BufRead *.py
    \ setlocal tabstop=4 |
    \ setlocal softtabstop=4 |
    \ setlocal shiftwidth=4 |
    \ setlocal textwidth=78 |
    \ setlocal expandtab |
    \ setlocal autoindent |
    \ setlocal fileformat=unix |
    \ setlocal spell |
    \ setlocal spelllang=en

  " c, cpp & arduino {{{2
  au FileType arduino,cpp,c
    \ setlocal spell |
    \ setlocal spelllang=en


  " Arduino & cpp - switch to header / cpp file {{{2
  " https://vim.fandom.com/wiki/Easily_switch_between_source_and_header_file
  function! SwitchSourceHeader()
      if (expand('%:e') == "c" || expand('%:e') == "cpp")
          return "%<.h"
      else
          let l:basename = expand("%<")
          if filereadable(basename..".cpp")
              return "%<.cpp"
          elseif filereadable(basename..".c")
              return "%<.c"
          else
              throw "Failed to find c/cpp file"
          endif
      endif
  endfunction
  "
  au FileType arduino,cpp,c
    \ nnoremap <buffer> <Leader>oo :execute 'edit' SwitchSourceHeader()<CR> |
    \ nnoremap <buffer> <Leader>oO :execute 'vsplit' SwitchSourceHeader()<CR> |
    \ nmap <buffer> <Leader>OO <Leader>oO


  " html, php & markdown {{{2
  au FileType html,php,markdown
    \ setlocal tabstop=2 |
    \ setlocal softtabstop=2 |
    \ setlocal shiftwidth=2 |
    \ setlocal spell

  " yaml {{{2
  au FileType yaml
    \ setlocal tabstop=2 |
    \ setlocal softtabstop=2 |
    \ setlocal shiftwidth=2

  " dart {{{2
  au FileType dart
    \ setlocal tabstop=2 |
    \ setlocal softtabstop=2 |
    \ setlocal shiftwidth=2 |
    \ setlocal smartindent

  " manpages {{{2
  au FileType man
    \ setlocal nolist

  " zephyr RTOS tab indentation {{{2
  au BufRead ~/zephyrproject/zephyr/*
    \ setlocal noexpandtab |
    \ setlocal shiftwidth=8 |
    \ setlocal softtabstop=0

  " no line numbers in terminal {{{2
  au TerminalOpen *
    \ setlocal nonumber norelativenumber

  " fix todo.txt mappings conflicting with paste shortcut {{{2
  " (these are used for changing the due date; I have prefixed them with
  " <localleader>t
  "
  " Omnifunc - <C-x><C-o>
  au FileType todo
    \ nunmap <buffer> <localleader>p|
    \ nmap <silent> <buffer> <localleader>tp <Plug>TodotxtIncrementDueDateNormal|
    \ vunmap <buffer> <localleader>p|
    \ vmap <silent> <buffer> <localleader>tp <Plug>TodotxtIncrementDueDateVisual|
    \ nunmap <buffer> <localleader><S-P>|
    \ nmap <buffer> <localleader>tP <Plug>TodotxtDecrementDueDateNormal|
    \ vunmap <buffer> <localleader><S-P>|
    \ vmap <buffer> <localleader>tP <Plug>TodotxtDecrementDueDateVisual|
    \ setlocal omnifunc=todo#Complete
  " }}}2

augroup END
" }}}1

" WINDOW SPLITS {{{
set splitbelow splitright

" Remap splits navigation to just CTRL + hjkl
nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l

nnoremap <leader>w <C-w>
cnoreabbrev <expr> vsv (getcmdtype() == ':') ? "vert sv" : "vsv"
cnoreabbrev <expr> vterm (getcmdtype() == ':') ? "vert term" : "vterm"
" }}}

" MISC mappings {{{1
" :;; to enter q: command line history
" https://superuser.com/questions/470727/how-to-paste-yanked-text-to-vim-command-line
"nnoremap ; :
cnoremap ;; <c-f>

" see :h Y
nnoremap Y y$

" :bb lists buffers and types :b
"cmap bb buffers<CR>:b
nnoremap <leader>b :buffers<CR>:b

" Nbsp C-S-Space
"imap <C-S-Space> <C-V>u00a0
imap <C-S-Space>  

" space-space goes down
nmap <leader><leader> <C-F>
vmap <leader><leader> <C-F>

" Normal mode command to write file
nmap <leader>u :up<CR>

" Map <C-L> (redraw screen) to also turn off search highlighting until the
" next search
nnoremap <leader><C-L> :nohl<CR><C-L>

command Czmap :source ~/scripts/cz-mappings-local.vim

command Gterm :call system('x-terminal-emulator >/dev/null 2>&1 &')

" Change current directory for current window to the directory containing the
" current file.
command Lcd :lcd %:p:h

command Gittab :tabnew | :G | :only | :vert term

" Leader y and p system clipboard {{{2
nmap <leader>p "+p
vmap <leader>p "+p
nmap <leader>P "+P
vmap <leader>P "+P
nmap <leader>y "+y
vmap <leader>y "+y
nmap <leader>Y "+Y
vmap <leader>Y "+Y
nmap <leader>d "+d
vmap <leader>d "+d
nmap <leader>D "+D
vmap <leader>D "+D

" :make with <leader>m {{{2
nmap <leader>m :make<CR>
command PioMake
    \ nmap <lt>leader>mm :make<CR>|
    \ nmap <lt>leader>mu :make! upload<CR>|
    \ nmap <lt>leader>mc :make! check<CR>|
    \ nmap <lt>leader>mt :make! test<CR>|
    \ nunmap <lt>leader>m
" MISC mappings }}}1

" Hardcopy print options {{{1
" The best way to do this is :ha > file.eps and print that manually
set printencoding=iso-8859-2
set printoptions=paper:A4,header:0
" }}}

" PLUGIN CONFIG {{{1
" airline {{{2
set laststatus=2

" gitgutter {{{2
"let g:gitgutter_git_executable = 'C:\Program Files\Git\bin\git.exe'

" netrw {{{2
let g:netrw_liststyle = 3
" All of ~, \~, and \\~ caused errors - probably bug somewhere in netrw logic
" to invert regex rules (press a key to cycle through inverted modes)
" [~] is a workaround
let g:netrw_list_hide='.*\.un[~]$,^\..*\.swp$,\..*[~]$'

" open browser links (gx)
" https://vi.stackexchange.com/questions/5032/gx-not-opening-url-in-gvim-but-works-in-terminal/5034#5034
let g:netrw_browsex_viewer= "setsid xdg-open"

" youcompleteme {{{2
" Do not pop up when idle in normal mode
let g:ycm_auto_hover=""
nmap <leader>K <plug>(YCMHover)
nmap <leader>gd :YcmCompleter GoTo<CR>
nmap <leader>f :YcmCompleter FixIt<CR>
nmap <leader>= :YcmCompleter Format<CR>
nnoremap <silent> <leader>cw <cmd>execute 'YcmCompleter RefactorRename' input( 'Rename to: ' )<CR>
" use ctrl+space to trigger semantic completion e.g. in C files

" vimspector {{{2
let g:vimspector_base_dir=$HOME.'/.vim/bundle/vimspector'
" this didn't seem to work, needed to do this instead:
" cd ~/.vim/plugged/vimspector
" ./install_gadget.py --force-enable-java --enable-cpp --update-gadget-config
"let g:vimspector_install_gadgets = [ 'java-debug-adapter' ]

let g:vimspector_enable_mappings='HUMAN'
nmap <Leader>di <Plug>VimspectorBalloonEval
xmap <Leader>di <Plug>VimspectorBalloonEval

" Tell YCM where to find the plugin.
let g:ycm_java_jdtls_extension_path = [
  \ '~/.vim/bundle/vimspector/gadgets/linux'
  \ ]


" indentLine {{{2
"let g:indentLine_fileTypeExclude = ['markdown,tex']

" syntax for amsmath in LaTeX {{{2
" http://www.drchip.org/astronaut/vim/vbafiles/amsmath.vba.gz
" do NOT install this, it seems to conflict with vimtex

" Disable syntax highlight in lstlisting environment in LaTeX {{{2
" (solves problems with '$' characters, etc.)
" http://www.drchip.org/astronaut/vim/vbafiles/lstlisting.vba.gz

" vim-ditto {{{2
" Use autocmds to check your text automatically and keep the highlighting
" up to date (easier):
"au FileType markdown,text,tex DittoOn  " Turn on Ditto's autocmds
nmap <leader>di <Plug>ToggleDitto      " Turn Ditto on and off

" If you don't want the autocmds, you can also use an operator to check
" specific parts of your text:
" vmap <leader>d <Plug>Ditto           " Call Ditto on visual selection
" nmap <leader>d <Plug>Ditto           " Call Ditto on operator movement

nmap =d <Plug>DittoNext                " Jump to the next word
nmap -d <Plug>DittoPrev                " Jump to the previous word
nmap +d <Plug>DittoGood                " Ignore the word under the cursor
"nmap _d <Plug>DittoBad                 " Stop ignoring the word under the cursor
nmap ]d <Plug>DittoMore                " Show the next matches
nmap [d <Plug>DittoLess                " Show the previous matches

" vim-startify {{{2
let g:startify_bookmarks = [
    \ {'V': '~/.vimrc'},
    \ {'Z': '~/.zshrc'},
    \ {'L': '~/Documents/LAB/'},
    \ {'S': '~/source/repos/'},
    \ {'T': '~/Documents/notes/todo.txt'},
    \ {'N': '~/Documents/notes/index.md'},
    \ {'I': '~/Documents/notes/linux/install/$HOST.md'},
    \ ]

nnoremap <leader>S :Startify<CR>

let g:startify_custom_header = 'startify#pad(startify#fortune#boxed())'

" vim-markdown {{{2
let g:vim_markdown_folding_level = 2
let g:vim_markdown_folding_style_pythonic = 1
let g:vim_markdown_toc_autofit = 1
let g:vim_markdown_auto_insert_bullets = 0
"let g:vim_markdown_new_list_item_indent = 2
let g:vim_markdown_new_list_item_indent = 0
let g:vim_markdown_math = 1

" vimtex {{{2
let g:tex_flavor='latex'
let g:vimtex_view_method='zathura'
let g:vimtex_quickfix_mode=0
let g:vimtex_syntax_nospell_comments=1
let g:tex_conceal='abdmg'
let g:vimtex_fold_enabled=1
let g:vimtex_syntax_custom_cmds = [
    \ {'name': 'sisetup', 'argspell': 0},
    \]

" ultisnips {{{2
let g:UltiSnipsSnippetDirectories=[$HOME.'/.vim/UltiSnips']
let g:UltiSnipsExpandTrigger="<C-l>"
let g:UltiSnipsJumpForwardTrigger="<C-j>"
let g:UltiSnipsJumpBackwardTrigger="<C-k>"
" To refresh snipptes, run:
" :call UltiSnips#RefreshSnippets()

" noweb {{{2
au BufRead,BufNewFile *.m.nw let noweb_language = "matlab"
" cannot move to ~/.vim/ftdetect/nw.vim, need to set noweb_language first
au BufRead,BufNewFile *.nw set filetype=noweb
let noweb_backend = "tex"
let noweb_fold_code = 1

" img-paste {{{2
autocmd FileType markdown nmap <buffer><silent> <leader>ip :call mdip#MarkdownClipboardImage()<CR>
" Defaults are fine:
"let g:mdip_imgdir = 'img'
"let g:mdip_imgname = 'image'

" fastfold {{{2
" Enable fastfold even for 'expr' (vimtex)
" This doesn't seem to work:
"let g:fastfold_foldmethods = ['syntax', 'expr']
" This does:
let g:fastfold_force = 1
" (Use 'zuz' to manually update folds.)

" vim-easy-align {{{2
xmap gA <Plug>(EasyAlign)
nmap gA <Plug>(EasyAlign)
" e.g. gAip*| for aligning markdown tables

" showmultibase: HEX2BIN, etc {{{2
let g:ShowMultiBase_General_UseDefaultMappings=0
nnoremap <leader>H :call ShowMultiBase()<CR>

" plugin config }}}1

" Source the machine-specific vimrc (does not need to exist)
" legacy
let s:vimrc_local_legacy=$HOME."/.vimrc-local"
if filereadable(s:vimrc_local_legacy)
    silent! execute "source " . s:vimrc_local_legacy
    echoerr "You are using legacy .vimrc-local."
endif
" new
silent! source $HOME/.vim/vimrc-local-post

" vim: foldmethod=marker
