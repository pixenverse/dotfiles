-- ============================================================================
-- Core Options
-- ============================================================================

local opt = vim.opt

-- Leader key (MUST be before plugins)
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Line numbers
opt.number = true
opt.relativenumber = true
opt.signcolumn = "yes"

-- Tabs & indentation (2 spaces for JS/TS)
opt.tabstop = 2
opt.shiftwidth = 2
opt.softtabstop = 2
opt.expandtab = true
opt.smartindent = true
opt.breakindent = true

-- Search
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true
opt.incsearch = true

-- Appearance
opt.termguicolors = true
opt.cursorline = true
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.wrap = false
opt.showmode = false          -- Shown in statusline instead
opt.laststatus = 3            -- Global statusline
opt.pumheight = 10            -- Popup menu height
opt.cmdheight = 1

-- Splits
opt.splitbelow = true
opt.splitright = true

-- Undo & backup
opt.undofile = true
opt.undolevels = 10000
opt.swapfile = false
opt.backup = false
opt.writebackup = false

-- Performance
opt.updatetime = 200
opt.timeoutlen = 400
opt.redrawtime = 1500

-- Completion
opt.completeopt = "menu,menuone,noselect"
opt.wildmode = "longest:full,full"

-- Misc
opt.mouse = "a"
opt.clipboard = "unnamedplus"  -- System clipboard
opt.confirm = true             -- Confirm to save on quit
opt.fillchars = { eob = " " }
opt.smoothscroll = true
opt.foldlevel = 99
opt.foldlevelstart = 99

-- Grep with ripgrep
opt.grepformat = "%f:%l:%c:%m"
opt.grepprg = "rg --vimgrep"
