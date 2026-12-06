-- ============================================================================
-- config/lazy.lua
-- Bootstraps lazy.nvim itself, then hands off to every spec under
-- lua/plugins/*.lua (imported as a whole directory below).
-- ============================================================================

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  local out = vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = {
    { import = "plugins" },
  },
  defaults = {
    lazy = true, -- everything is lazy-loaded unless a spec opts out
  },
  install = { colorscheme = { "nordic" } },
  checker = { enabled = true, notify = false }, -- background update checks, no popup spam
  change_detection = { notify = false },
  performance = {
    rtp = {
      disabled_plugins = {
        "gzip",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
        "netrwPlugin", -- oil.nvim replaces netrw entirely, see lua/plugins/explorer.lua
      },
    },
  },
  ui = {
    border = "rounded",
    -- Explicit, single-style Nerd Font icon set, pinned here rather than
    -- left to lazy.nvim's own internal default -- keeps every icon in the
    -- panel the same glyph family instead of drifting across updates.
    icons = {
      cmd = " ",
      config = "",
      debug = "* ",
      event = " ",
      favorite = " ",
      ft = " ",
      init = " ",
      import = " ",
      keys = " ",
      lazy = "󰒲 ",
      loaded = "●",
      not_loaded = "○",
      plugin = " ",
      runtime = " ",
      require = "󰢱 ",
      source = " ",
      start = " ",
      task = "✔ ",
      list = { "●", "➜", "★", "‒" },
    },
  },
})
