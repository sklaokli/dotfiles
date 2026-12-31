-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua

local group = vim.api.nvim_create_augroup("user_config", { clear = true })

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
