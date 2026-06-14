-- Editor options. Font/padding/transparency come from foot; colors from kanagawa.
local o = vim.opt

-- chrome
o.number = true
o.relativenumber = true -- counts beat hjkl-spam, especially on Halmak
o.signcolumn = "yes"
o.cursorline = true
o.termguicolors = true
o.winborder = "rounded" -- floats match the rice's rounded corners
o.fillchars = { eob = " " } -- no ~ column past the buffer end
o.shortmess:append("I") -- no intro screen
o.showmode = false -- lualine shows the mode
o.wrap = false

-- scrolling (ported from the old config)
o.scrolloff = 8
o.sidescrolloff = 8

-- indentation
o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2
o.softtabstop = 2
o.smartindent = true

-- search
o.ignorecase = true
o.smartcase = true

-- files
o.undofile = true
o.swapfile = false
o.updatetime = 250

-- windows
o.splitright = true
o.splitbelow = true

-- system clipboard via wl-clipboard on the rice
o.clipboard = "unnamedplus"

-- diagnostics rendering lives in lua/lsp.lua
