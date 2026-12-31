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
opt.showmode = false          -- shown in the custom statusline badge
opt.laststatus = 3            -- single global statusline across splits
opt.winborder = "rounded"     -- rounded borders on all floating windows (Neovim 0.11+)

-- Catppuccin Mocha palette (zero plugins; transparent bg matches Ghostty)
local mocha = {
    base = "#1e1e2e",
    mantle = "#181825",
    surface0 = "#313244",
    surface1 = "#45475a",
    surface2 = "#585b70",
    overlay0 = "#6c7086",
    overlay2 = "#9399b2",
    subtext0 = "#a6adc8",
    text = "#cdd6f4",
    lavender = "#b4befe",
    blue = "#89b4fa",
    sky = "#89dceb",
    teal = "#94e2d5",
    green = "#a6e3a1",
    yellow = "#f9e2af",
    peach = "#fab387",
    red = "#f38ba8",
    mauve = "#cba6f7",
}

local function apply_catppuccin()
    local hl = vim.api.nvim_set_hl
    -- UI
    hl(0, "Normal", { fg = mocha.text, bg = "none" })
    hl(0, "NormalFloat", { fg = mocha.text, bg = "none" })
    hl(0, "FloatBorder", { fg = mocha.blue, bg = "none" })
    hl(0, "FloatTitle", { fg = mocha.blue, bg = "none", bold = true })
    hl(0, "CursorLine", { bg = mocha.surface0 })
    hl(0, "CursorLineNr", { fg = mocha.lavender, bold = true })
    hl(0, "LineNr", { fg = mocha.overlay0 })
    hl(0, "SignColumn", { bg = "none" })
    hl(0, "WinSeparator", { fg = mocha.surface1 })
    hl(0, "Visual", { bg = mocha.surface1 })
    hl(0, "Search", { fg = mocha.base, bg = mocha.yellow })
    hl(0, "CurSearch", { fg = mocha.base, bg = mocha.peach, bold = true })
    hl(0, "IncSearch", { fg = mocha.base, bg = mocha.peach, bold = true })
    hl(0, "MatchParen", { fg = mocha.peach, bg = mocha.surface1, bold = true })
    hl(0, "Pmenu", { fg = mocha.text, bg = mocha.surface0 })
    hl(0, "PmenuSel", { fg = mocha.base, bg = mocha.blue, bold = true })
    hl(0, "NonText", { fg = mocha.surface2 })
    hl(0, "Whitespace", { fg = mocha.surface2 })
    hl(0, "Directory", { fg = mocha.blue })
    hl(0, "Title", { fg = mocha.blue, bold = true })
    hl(0, "ErrorMsg", { fg = mocha.red, bold = true })
    hl(0, "WarningMsg", { fg = mocha.yellow })

    -- Syntax
    hl(0, "Comment", { fg = mocha.overlay0, italic = true })
    hl(0, "Constant", { fg = mocha.peach })
    hl(0, "String", { fg = mocha.green })
    hl(0, "Character", { fg = mocha.teal })
    hl(0, "Number", { fg = mocha.peach })
    hl(0, "Boolean", { fg = mocha.peach })
    hl(0, "Identifier", { fg = mocha.text })
    hl(0, "Function", { fg = mocha.blue })
    hl(0, "Statement", { fg = mocha.mauve })
    hl(0, "Conditional", { fg = mocha.mauve })
    hl(0, "Repeat", { fg = mocha.mauve })
    hl(0, "Keyword", { fg = mocha.mauve })
    hl(0, "Operator", { fg = mocha.sky })
    hl(0, "PreProc", { fg = mocha.mauve })
    hl(0, "Type", { fg = mocha.yellow })
    hl(0, "Special", { fg = mocha.peach })
    hl(0, "Delimiter", { fg = mocha.overlay2 })

    -- Diagnostics
    hl(0, "DiagnosticError", { fg = mocha.red })
    hl(0, "DiagnosticWarn", { fg = mocha.yellow })
    hl(0, "DiagnosticInfo", { fg = mocha.sky })
    hl(0, "DiagnosticHint", { fg = mocha.teal })

    -- Markdown (Tree-sitter + classic syntax fallbacks)
    hl(0, "@markup.heading.1", { fg = mocha.blue, bold = true })
    hl(0, "@markup.heading.2", { fg = mocha.lavender, bold = true })
    hl(0, "@markup.heading.3", { fg = mocha.teal, bold = true })
    hl(0, "@markup.heading.4", { fg = mocha.yellow, bold = true })
    hl(0, "@markup.heading.5", { fg = mocha.peach, bold = true })
    hl(0, "@markup.heading.6", { fg = mocha.mauve, bold = true })
    hl(0, "@markup.strong", { fg = mocha.text, bold = true })
    hl(0, "@markup.italic", { fg = mocha.text, italic = true })
    hl(0, "@markup.strikethrough", { fg = mocha.overlay0, strikethrough = true })
    hl(0, "@markup.raw", { fg = mocha.peach, bg = mocha.surface0 })
    hl(0, "@markup.raw.block", { fg = mocha.text })
    hl(0, "@markup.link", { fg = mocha.sky })
    hl(0, "@markup.link.label", { fg = mocha.sky, underline = true })
    hl(0, "@markup.link.url", { fg = mocha.overlay2, italic = true })
    hl(0, "@markup.list", { fg = mocha.teal, bold = true })
    hl(0, "@markup.quote", { fg = mocha.subtext0, italic = true })
    hl(0, "markdownH1", { link = "@markup.heading.1" })
    hl(0, "markdownH2", { link = "@markup.heading.2" })
    hl(0, "markdownH3", { link = "@markup.heading.3" })
    hl(0, "markdownH4", { link = "@markup.heading.4" })
    hl(0, "markdownH5", { link = "@markup.heading.5" })
    hl(0, "markdownH6", { link = "@markup.heading.6" })
    hl(0, "markdownCode", { link = "@markup.raw" })
    hl(0, "markdownCodeBlock", { link = "@markup.raw.block" })
    hl(0, "markdownUrl", { link = "@markup.link.url" })
    hl(0, "markdownLinkText", { link = "@markup.link.label" })
    hl(0, "markdownListMarker", { link = "@markup.list" })
    hl(0, "markdownBlockquote", { link = "@markup.quote" })

    -- Statusline
    hl(0, "StatusLine", { fg = mocha.text, bg = mocha.surface0 })
    hl(0, "StatusLineNC", { fg = mocha.overlay0, bg = mocha.mantle })
    hl(0, "StlModeNormal", { fg = mocha.base, bg = mocha.blue, bold = true })
    hl(0, "StlModeInsert", { fg = mocha.base, bg = mocha.green, bold = true })
    hl(0, "StlModeVisual", { fg = mocha.base, bg = mocha.mauve, bold = true })
    hl(0, "StlModeCommand", { fg = mocha.base, bg = mocha.peach, bold = true })
    hl(0, "StlModeReplace", { fg = mocha.base, bg = mocha.red, bold = true })
    hl(0, "StlModeTerm", { fg = mocha.base, bg = mocha.teal, bold = true })
    hl(0, "StlMod", { fg = mocha.yellow, bg = mocha.surface0, bold = true })
    hl(0, "StlRo", { fg = mocha.red, bg = mocha.surface0, bold = true })
    hl(0, "StlMuted", { fg = mocha.subtext0, bg = mocha.surface0 })
    hl(0, "StlSep", { fg = mocha.surface2, bg = mocha.surface0 })
end

apply_catppuccin()

-- Global Catppuccin statusline (zero plugins, zero shell forks)
local stl_modes = {
    n = { "NORMAL", "StlModeNormal" },
    no = { "O-PEND", "StlModeNormal" },
    i = { "INSERT", "StlModeInsert" },
    ic = { "INSERT", "StlModeInsert" },
    v = { "VISUAL", "StlModeVisual" },
    V = { "V-LINE", "StlModeVisual" },
    ["\22"] = { "V-BLOCK", "StlModeVisual" },
    c = { "COMMAND", "StlModeCommand" },
    R = { "REPLACE", "StlModeReplace" },
    t = { "TERM", "StlModeTerm" },
}

function _G.user_statusline()
    local mode_info = stl_modes[vim.fn.mode()] or { vim.fn.mode(), "StlModeNormal" }
    local mode = string.format("%%#%s# %s %%#StatusLine#", mode_info[2], mode_info[1])
    local file = " %f"
    local mod = vim.bo.modified and " %#StlMod#[+]%#StatusLine#" or ""
    local ro = vim.bo.readonly and " %#StlRo#[RO]%#StatusLine#" or ""
    local ft = vim.bo.filetype ~= "" and vim.bo.filetype or "plain"
    return table.concat({
        mode,
        file,
        mod,
        ro,
        "%=",
        "%#StlMuted#",
        ft,
        " %#StlSep#│%#StatusLine# %l:%c ",
    })
end

opt.statusline = "%!v:lua.user_statusline()"

-- Clipboard & files
opt.clipboard = "unnamedplus" -- sync y/p directly with system clipboard
-- Over SSH or without a local display server, copy via OSC 52 (works through tmux & Ghostty)
local in_ssh = vim.env.SSH_TTY ~= nil or vim.env.SSH_CONNECTION ~= nil
local has_display = (vim.env.WAYLAND_DISPLAY ~= nil and vim.env.WAYLAND_DISPLAY ~= "")
    or (vim.env.DISPLAY ~= nil and vim.env.DISPLAY ~= "")
if in_ssh or not has_display then
    local osc52 = require("vim.ui.clipboard.osc52")
    local osc52_cache = { lines = {}, regtype = "v" }
    local function osc52_copy(reg)
        local copy_fn = osc52.copy(reg)
        return function(lines, regtype)
            osc52_cache.lines = lines
            osc52_cache.regtype = regtype
            copy_fn(lines, regtype)
        end
    end
    local function osc52_paste()
        return { osc52_cache.lines, osc52_cache.regtype }
    end
    vim.g.clipboard = {
        name = "OSC 52",
        copy = { ["+"] = osc52_copy("+"), ["*"] = osc52_copy("*") },
        paste = { ["+"] = osc52_paste, ["*"] = osc52_paste },
    }
end
opt.undofile = true           -- persist undo history across sessions
opt.swapfile = false          -- avoid .swp file clutter
opt.updatetime = 250
opt.timeoutlen = 400
opt.confirm = true            -- prompt to save instead of failing on :q

-- Indentation & subtle whitespace markers
opt.expandtab = true
opt.shiftwidth = 4
opt.tabstop = 4
opt.softtabstop = 4
opt.smartindent = true
opt.list = true
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

-- Search, live replace preview, & native fuzzy/grep tools
opt.ignorecase = true         -- case-insensitive search...
opt.smartcase = true          -- ...unless pattern contains uppercase
opt.incsearch = true
opt.hlsearch = true
opt.inccommand = "split"      -- live preview of :s substitutions in a split
opt.path:append("**")         -- allow :find to search recursively
opt.wildignore:append({ "*/.git/*", "*/node_modules/*" })
if vim.fn.executable("rg") == 1 then
    opt.grepprg = "rg --vimgrep --smart-case"
    opt.grepformat = "%f:%l:%c:%m"
end

-- Natural split directions & cleaner Netrw
opt.splitright = true
opt.splitbelow = true
vim.g.netrw_banner = 0
vim.g.netrw_liststyle = 3     -- tree view
vim.g.netrw_winsize = 25

-- Keymaps
local map = vim.keymap.set

-- Clear search highlight with Esc
map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })

-- Quick save, quit, external open, and built-in file explorer (Netrw)
map("n", "<leader>w", "<cmd>write<CR>", { desc = "Save file" })
map("n", "<leader>q", "<cmd>quit<CR>", { desc = "Quit window" })
map("n", "<leader>e", "<cmd>Explore<CR>", { desc = "Open file explorer" })
map("n", "<leader>x", function()
    local path = vim.fn.expand("%:p")
    if path == "" then
        vim.notify("No file path for current buffer", vim.log.levels.WARN)
        return
    end
    vim.ui.open(path)
end, { desc = "Open file externally (Papers / Firefox)" })

-- Floating fzf file & live-grep pickers (zero plugins; inherits Catppuccin FZF_DEFAULT_OPTS)
local function fzf_float(title, cmd, on_select)
    local origin_win = vim.api.nvim_get_current_win()
    local tmp = vim.fn.tempname()
    local buf = vim.api.nvim_create_buf(false, true)
    local width = math.floor(vim.o.columns * 0.8)
    local height = math.floor(vim.o.lines * 0.75)
    local win = vim.api.nvim_open_win(buf, true, {
        relative = "editor",
        width = width,
        height = height,
        row = math.floor((vim.o.lines - height) / 2) - 1,
        col = math.floor((vim.o.columns - width) / 2),
        style = "minimal",
        border = "rounded",
        title = " " .. title .. " ",
        title_pos = "center",
    })

    vim.fn.jobstart({ "sh", "-c", cmd .. " > " .. vim.fn.shellescape(tmp) }, {
        term = true,
        on_exit = function(_, code)
            vim.schedule(function()
                if vim.api.nvim_win_is_valid(win) then
                    vim.api.nvim_win_close(win, true)
                end
                if vim.api.nvim_buf_is_valid(buf) then
                    vim.api.nvim_buf_delete(buf, { force = true })
                end
                local lines = vim.fn.filereadable(tmp) == 1 and vim.fn.readfile(tmp) or {}
                pcall(os.remove, tmp)
                local key = lines[1] or ""
                local sel = lines[2]
                if code == 0 and sel and sel ~= "" then
                    if vim.api.nvim_win_is_valid(origin_win) then
                        vim.api.nvim_set_current_win(origin_win)
                    end
                    local open_cmd = key == "ctrl-v" and "vsplit"
                        or key == "ctrl-x" and "split"
                        or "edit"
                    on_select(sel, open_cmd)
                end
            end)
        end,
    })
    vim.cmd.startinsert()
end

if vim.fn.executable("fzf") == 1 then
    local fd_cmd = vim.fn.executable("fdfind") == 1 and "fdfind --type f --hidden --follow --exclude .git"
        or vim.fn.executable("fd") == 1 and "fd --type f --hidden --follow --exclude .git"
        or "find . -type f -not -path '*/.git/*'"
    local fzf_split_opts = "--expect=ctrl-v,ctrl-x --header='Enter: open  Ctrl-v: vsplit  Ctrl-x: split'"

    map("n", "<leader>f", function()
        local cmd = fd_cmd .. " | fzf --reverse --prompt='Files ❯ ' " .. fzf_split_opts
        fzf_float("Find Files", cmd, function(sel, open_cmd)
            vim.cmd[open_cmd](vim.fn.fnameescape(sel))
        end)
    end, { desc = "Fuzzy find files (fzf)" })

    if vim.fn.executable("rg") == 1 then
        map("n", "<leader>g", function()
            local cmd = "fzf --reverse --disabled --delimiter=: --prompt='Grep ❯ ' "
                .. fzf_split_opts
                .. " --bind 'change:reload:rg --line-number --no-heading --smart-case -- {q} || true'"
            fzf_float("Live Grep", cmd, function(sel, open_cmd)
                local path, lnum = sel:match("^(.-):(%d+):")
                if path then
                    vim.cmd[open_cmd](vim.fn.fnameescape(path))
                    vim.api.nvim_win_set_cursor(0, { tonumber(lnum), 0 })
                    vim.cmd("normal! zz")
                end
            end)
        end, { desc = "Live grep (rg + fzf)" })
    else
        map("n", "<leader>g", ":silent grep! ", { desc = "Grep with ripgrep" })
    end
else
    map("n", "<leader>f", ":find *", { desc = "Find file recursively" })
    map("n", "<leader>g", ":silent grep! ", { desc = "Grep with ripgrep" })
end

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

-- Smart j/k on wrapped lines (keeps 5j/10k on real line numbers)
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true, desc = "Down (wrap-aware)" })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true, desc = "Up (wrap-aware)" })

-- Buffer & quickfix navigation
map("n", "]b", "<cmd>bnext<CR>", { desc = "Next buffer" })
map("n", "[b", "<cmd>bprevious<CR>", { desc = "Previous buffer" })
map("n", "<leader>bd", "<cmd>bdelete<CR>", { desc = "Delete buffer" })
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

-- Restore last cursor position when reopening a file (skips git commits)
vim.api.nvim_create_autocmd("BufReadPost", {
    group = group,
    callback = function(args)
        local ft = vim.bo[args.buf].filetype
        if ft == "gitcommit" or ft == "gitrebase" then
            return
        end
        local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
        local lcount = vim.api.nvim_buf_line_count(args.buf)
        if mark[1] > 0 and mark[1] <= lcount then
            pcall(vim.api.nvim_win_set_cursor, 0, mark)
        end
    end,
})

-- Word-wrap prose files (keeps code unwrapped)
vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = { "text", "markdown", "gitcommit" },
    callback = function()
        vim.opt_local.wrap = true
        vim.opt_local.linebreak = true
        vim.opt_local.breakindent = true
    end,
})

-- Markdown reading polish: conceal syntax, Tree-sitter, fzf heading jumper
vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = "markdown",
    callback = function(args)
        vim.opt_local.conceallevel = 2
        vim.opt_local.concealcursor = ""
        pcall(vim.treesitter.start, args.buf)

        -- <leader>o: jump to Markdown headings via fzf (skips fenced code blocks)
        map("n", "<leader>o", function()
            local lines = vim.api.nvim_buf_get_lines(args.buf, 0, -1, false)
            local headings = {}
            local in_fence = false
            for idx, line in ipairs(lines) do
                if line:match("^%s*```") or line:match("^%s*~~~") then
                    in_fence = not in_fence
                elseif not in_fence and line:match("^#+%s+") then
                    headings[#headings + 1] = string.format("%d:%s", idx, line)
                end
            end
            if #headings == 0 then
                vim.notify("No Markdown headings found", vim.log.levels.INFO)
                return
            end
            if vim.fn.executable("fzf") ~= 1 then
                vim.cmd("normal! gO")
                return
            end
            local list_tmp = vim.fn.tempname()
            vim.fn.writefile(headings, list_tmp)
            local cmd = "fzf --reverse --delimiter=: --with-nth=2.. --prompt='Headings ❯ '"
                .. " --expect=ctrl-v,ctrl-x --header='Enter: jump  Ctrl-v: vsplit  Ctrl-x: split' < "
                .. vim.fn.shellescape(list_tmp)
                .. "; rc=$?; rm -f "
                .. vim.fn.shellescape(list_tmp)
                .. "; exit $rc"
            fzf_float("Markdown Headings", cmd, function(sel, open_cmd)
                local lnum = tonumber(sel:match("^(%d+):"))
                if lnum then
                    if open_cmd ~= "edit" then
                        vim.cmd(open_cmd)
                    end
                    vim.api.nvim_win_set_cursor(0, { lnum, 0 })
                    vim.cmd("normal! zz")
                end
            end)
        end, { buffer = args.buf, desc = "Jump to Markdown heading" })
    end,
})

-- Thai Kedmanee langmap (Normal/Visual/Operator commands work even while Thai layout is active)
opt.langmap = table.concat({
    [[ๅ1,ภ4,ถ5,ุ6,ึ7,ค8,ต9,จ0,ข-,ช=]],
    [[๑@,๒#,๓$,๔%,ู^,฿&,๕*,๖(,๗),๘_,๙+]],
    [[ๆq,ไw,ำe,พr,ะt,ัy,ีu,รi,นo,ยp,บ[,ล],ฃ\\]],
    [[๐Q,ฎE,ฑR,ธT,ํY,๊U,ณI,ฯO,ญP,ฐ{,ฅ|]],
    [[ฟa,หs,กd,ดf,เg,้h,่j,าk,สl,ว\;,ง']],
    [[ฤA,ฆS,ฏD,โF,ฌG,็H,๋J,ษK,ศL,ซ:]],
    [[ผz,ปx,แc,อv,ิb,ืn,ทm,ม\,,ใ.,ฝ/]],
    [[ฉC,ฮV,ฺB,์N,ฒ<,ฬ>,ฦ?]],
}, ",")

-- Optional untracked machine-local override (~/.config/nvim/local.lua)
local local_cfg = vim.fn.stdpath("config") .. "/local.lua"
if vim.fn.filereadable(local_cfg) == 1 then
    dofile(local_cfg)
end
