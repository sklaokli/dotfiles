-- Options are automatically loaded before lazy.nvim startup
-- Default options: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua

local opt = vim.opt

-- Indentation & readability (4-space default; 2-space override for Lua/YAML/JSON/Markdown in autocmds.lua)
opt.shiftwidth = 4
opt.tabstop = 4
opt.softtabstop = 4
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.swapfile = false
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

-- Clipboard: system clipboard locally, OSC 52 over SSH or without a display server
opt.clipboard = "unnamedplus"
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
