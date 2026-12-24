# Neovim Cheatsheet (custom)

Leader: Space

## Basic
- <leader>w        Save
- <leader>q        Quit
- <leader>h        Clear search highlight
- <leader>?        Open this cheatsheet

## Files / Navigation
- <leader>e        Neo-tree (file sidebar)
- <leader>o        Oil (file explorer)
- <leader>ff       Find files (Telescope)
- <leader>fg       Live grep (Telescope)
- <leader>fb       Buffers (Telescope)
- <leader>fh       Help tags (Telescope)
- <leader>fd       Diagnostics (Telescope)

## Windows / Splits
- <leader>Ws      Horizontal split
- <leader>Wv      Vertical split
- <leader>Wc      Close window
- <leader>Wo      Close other windows
- Ctrl+h/j/k/l    Move between windows
- Ctrl+w w        Cycle windows (native)
- Ctrl+w =        Equalize window sizes (native)
- Ctrl+w r        Rotate windows (native)

## Buffers (open files)
- Tab / Shift+Tab Next / previous buffer
- <leader>fb      Buffer picker (Telescope)
- <leader>bd      Delete buffer
- <leader>bo      Close other buffers
- :b N            Jump to buffer number N

## File tree
- <leader>e       Toggle file tree
- Ctrl+h / Ctrl+l Switch between tree and code
- Enter (in tree) Open file
- q (in tree)     Close tree

## LSP / Code
- gd               Go to definition
- gD               Go to declaration
- gr               References (Telescope)
- gi               Implementation
- K                Hover docs
- <leader>rn       Rename symbol
- <leader>ca       Code action
- <leader>lf       Format buffer
- <leader>ls       Document symbols
- <leader>lS       Workspace symbols

## Diagnostics
- [d               Previous diagnostic
- ]d               Next diagnostic
- <leader>ld       Line diagnostic (float)
- <leader>xx       Trouble diagnostics
- <leader>xX       Trouble buffer diagnostics

## Debug (DAP)
- <leader>db       Toggle breakpoint
- <leader>dB       Conditional breakpoint
- <leader>dc       Start/Continue debug
- <leader>di       Step into
- <leader>do       Step over
- <leader>dO       Step out
- <leader>dr       Toggle REPL
- <leader>du       Toggle DAP UI
- <leader>dt       Debug Go test

## Tests (Neotest)
- <leader>tn       Run nearest test
- <leader>tf       Run file tests
- <leader>ts       Toggle test summary
- <leader>to       Open test output

## UI / Terminal
- <leader>ut       Theme picker (Telescope preview)
- <leader>ub       Toggle transparency
- <leader>uf       Toggle floating blur
- <leader>ui       Toggle indent guides
- <leader>tt       Toggle floating terminal
- Esc (terminal)   Terminal -> Normal mode

## Completion (Insert mode)
- Ctrl+Space       Open completion
- Enter            Confirm selection
- Tab / Shift-Tab  Next/Prev item or snippet jump
- Ctrl+e           Abort completion
