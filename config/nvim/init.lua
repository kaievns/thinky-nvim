-- thinky-nvim — Kanagawa-themed Neovim for the thinky rice.
-- Keymap philosophy: nuclear-option.nvim owns the keys (physical-position,
-- layout-translated). This config only adds <leader>-prefixed chrome binds
-- (lua/keymaps.lua) — candidates to fold into nuclear-option over time.

vim.g.mapleader = " " -- kanata holds Space for the NAV layer at 200ms; fast rolls resolve as a tap
vim.g.maplocalleader = ","

require("options")

-- bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup("plugins", {
  -- nuclear-option.nvim is developed locally as a sibling repo;
  -- falls back to github:kaievns/nuclear-option.nvim when absent
  dev = { path = "~/projects", fallback = true },
  install = { colorscheme = { "kanagawa" } },
  checker = { enabled = false }, -- no update polling
  change_detection = { notify = false },
  rocks = { enabled = false },
})

require("lsp")
require("keymaps")
require("special-buffers").setup() -- re-arm qf/help/man/netrw/term after nuclear's nuke
