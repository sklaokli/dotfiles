-- Minimal, zero-plugin Neovim configuration (~/.config/nvim/init.lua)
-- Designed for Neovim 0.11+ on Wayland (Ghostty + wl-clipboard + ripgrep)

-- Leader keys (must be set before keymaps)
vim.g.mapleader = " "
vim.g.maplocalleader = " "

local opt = vim.opt

-- UI & readability
opt.number = true             -- show line number on current line
opt.relativenumber = true     -- relative numbers for easy motions (5j, 10k, d3j)
opt.cursorline = true         -- highlight current line
opt.signcolumn = "yes"        -- keep sign column open so text never shifts
opt.scrolloff = 8             -- keep 8 lines of context above/below cursor
opt.sidescrolloff = 8
opt.wrap = false              -- no soft line wrapping
opt.termguicolors = true
opt.showmode = true

-- Match Ghostty's Catppuccin Mocha background seamlessly
vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })

-- Clipboard & files
opt.clipboard = "unnamedplus" -- sync y/p directly with system Wayland clipboard
opt.undofile = true           -- persist undo history across sessions
opt.swapfile = false          -- avoid .swp file clutter
opt.updatetime = 250
opt.timeoutlen = 400
opt.confirm = true            -- prompt to save instead of failing on :q

-- Indentation
opt.expandtab = true
opt.shiftwidth = 4
opt.tabstop = 4
opt.softtabstop = 4
opt.smartindent = true

-- Search & native fuzzy/grep tools
opt.ignorecase = true         -- case-insensitive search...
opt.smartcase = true          -- ...unless pattern contains uppercase
opt.incsearch = true
opt.hlsearch = true
opt.path:append("**")         -- allow :find to search recursively
opt.wildignore:append({ "*/.git/*", "*/node_modules/*" })
if vim.fn.executable("rg") == 1 then
    opt.grepprg = "rg --vimgrep --smart-case"
    opt.grepformat = "%f:%l:%c:%m"
end

-- Natural split directions
opt.splitright = true
opt.splitbelow = true

-- Keymaps
local map = vim.keymap.set

-- Clear search highlight with Esc
map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })

-- Quick save, quit, and built-in file explorer (Netrw)
map("n", "<leader>w", "<cmd>write<CR>", { desc = "Save file" })
map("n", "<leader>q", "<cmd>quit<CR>", { desc = "Quit window" })
map("n", "<leader>e", "<cmd>Explore<CR>", { desc = "Open file explorer" })

-- Native file find and ripgrep search (no plugins needed)
map("n", "<leader>f", ":find *", { desc = "Find file recursively" })
map("n", "<leader>g", ":silent grep! ", { desc = "Grep with ripgrep" })

-- Move between split windows with Ctrl+h/j/k/l
map("n", "<C-h>", "<C-w>h", { desc = "Focus left split" })
map("n", "<C-j>", "<C-w>j", { desc = "Focus lower split" })
map("n", "<C-k>", "<C-w>k", { desc = "Focus upper split" })
map("n", "<C-l>", "<C-w>l", { desc = "Focus right split" })

-- Keep cursor centered when scrolling or jumping through search results
map("n", "<C-d>", "<C-d>zz", { desc = "Half-page down centered" })
map("n", "<C-u>", "<C-u>zz", { desc = "Half-page up centered" })
map("n", "n", "nzzzv", { desc = "Next search result centered" })
map("n", "N", "Nzzzv", { desc = "Prev search result centered" })

-- Better visual mode editing
map("v", "<", "<gv", { desc = "Indent left and keep selection" })
map("v", ">", ">gv", { desc = "Indent right and keep selection" })
map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move selected lines down" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move selected lines up" })
map("x", "<leader>p", [["_dP]], { desc = "Paste over selection without losing clipboard" })

-- Quickfix navigation (pairs with :grep / <leader>g)
map("n", "]q", "<cmd>cnext<CR>zz", { desc = "Next quickfix item" })
map("n", "[q", "<cmd>cprev<CR>zz", { desc = "Prev quickfix item" })

-- Autocmds
local group = vim.api.nvim_create_augroup("UserConfig", { clear = true })

-- Briefly highlight yanked text for visual feedback
vim.api.nvim_create_autocmd("TextYankPost", {
    group = group,
    callback = function()
        vim.hl.on_yank({ timeout = 150 })
    end,
})

-- Auto-open quickfix window after :grep
vim.api.nvim_create_autocmd("QuickFixCmdPost", {
    group = group,
    pattern = "[^l]*",
    command = "cwindow",
})

-- Use 2-space indent for Lua, YAML, JSON, and Markdown
vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = { "lua", "yaml", "json", "markdown" },
    callback = function()
        vim.opt_local.shiftwidth = 2
        vim.opt_local.tabstop = 2
        vim.opt_local.softtabstop = 2
    end,
})

-- Optional untracked machine-local override (~/.config/nvim/local.lua)
local local_cfg = vim.fn.stdpath("config") .. "/local.lua"
if vim.fn.filereadable(local_cfg) == 1 then
    dofile(local_cfg)
end
