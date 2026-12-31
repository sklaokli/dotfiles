-- Bootstrap lazy.nvim, LazyVim, and plugins
require("config.lazy")

-- Optional untracked machine-local override (~/.config/nvim/local.lua)
local local_cfg = vim.fn.stdpath("config") .. "/local.lua"
if vim.fn.filereadable(local_cfg) == 1 then
  dofile(local_cfg)
end
