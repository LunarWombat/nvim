-- ============================================================================
-- core/options.lua
-- Fundamental Neovim settings. No plugins involved here -- pure vim.opt/vim.g.
-- ============================================================================

local opt = vim.opt
local g = vim.g

-- Leader keys must be set before lazy.nvim (or any plugin) loads.
g.mapleader = " "
g.maplocalleader = " "
g.have_nerd_font = true

-- ---------------------------------------------------------------------------
-- UI
-- ---------------------------------------------------------------------------
opt.termguicolors = true
opt.number = true
opt.relativenumber = true
opt.signcolumn = "yes"
opt.cursorline = true
opt.cursorlineopt = "number" -- highlight only the number, not the whole line: less visual noise
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.wrap = false
opt.linebreak = true
opt.list = true
opt.listchars = { tab = "> ", trail = "*", nbsp = "+" }
opt.fillchars = { eob = " ", fold = "+", foldopen = "+", foldclose = "-", foldsep = "+" }
opt.guicursor = "a:block"

-- Neovim 0.11+: a single global default border for every floating window
-- (LSP hover, signature help, diagnostic floats, :Lazy, :Mason, ...). This
-- one line does what used to require a dedicated UI plugin.
opt.winborder = "rounded"

-- Neovim 0.12+ only: round + cap the width of the native completion popup
-- menu too, so it matches everything else. Guarded so this config still
-- starts cleanly on a 0.11 install.
if vim.fn.has("nvim-0.12") == 1 then
	opt.pumborder = "rounded"
	opt.pummaxwidth = 60
end
opt.pumheight = 12

-- ---------------------------------------------------------------------------
-- Editing
-- ---------------------------------------------------------------------------
opt.expandtab = true
opt.shiftwidth = 4
opt.tabstop = 4
opt.softtabstop = 4
opt.smartindent = true
opt.breakindent = true

opt.ignorecase = true
opt.smartcase = true
opt.inccommand = "split" -- live preview for :s substitutions

opt.clipboard = "unnamedplus" -- requires wl-clipboard (Wayland/Hyprland) or xclip/xsel (X11)
opt.mouse = "a"

opt.undofile = true
opt.undolevels = 10000
opt.swapfile = false
opt.backup = false
opt.updatetime = 200
opt.timeoutlen = 400

opt.splitright = true
opt.splitbelow = true

-- Folding: native treesitter-powered folds. See lua/plugins/treesitter.lua
-- for the FileType autocommand that actually sets foldexpr per-buffer.
-- Start with everything unfolded.
opt.foldlevel = 99
opt.foldlevelstart = 99
opt.foldtext = "" -- Neovim's own default fold-text renderer (nicer than a hand-rolled one)

opt.completeopt = { "menu", "menuone", "noselect", "popup" }
opt.shortmess:append("c")

opt.confirm = true
opt.wildmode = "longest:full,full"

-- ---------------------------------------------------------------------------
-- Nerd Font
-- ---------------------------------------------------------------------------
-- Every icon in this config (lualine, bufferline, telescope, trouble,
-- which-key, blink.cmp kind icons) assumes a patched Nerd Font is the
-- active terminal font. See README.md for the recommended font + how it
-- plugs into a Hyprland/kitty setup.
