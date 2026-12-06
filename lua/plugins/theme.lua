-- ============================================================================
-- plugins/theme.lua
--
-- Every colorscheme available to the switcher (<leader>uc/<leader>up, see
-- lua/ui/theme-switcher.lua) is declared here. Cycling/persistence, plus the
-- transparency + muted-rainbow overrides layered on top of whichever one is
-- active, live in that file -- not here.
--
-- HOW TO ADD A THEME (three cases, none of them more than two lines):
--
--   1. A colorscheme that needs a *new plugin*: one lazy.nvim spec block
--      below -- with a `-- :colorscheme <name>` comment naming the exact
--      string the plugin registers -- plus one
--      `{ name = "<colorscheme-name>", label = "..." }` line in `M.themes`
--      in lua/ui/theme-switcher.lua. Nothing else has to change.
--   2. Another colorscheme shipped by a plugin that is *already* listed
--      below (nordfox next to carbonfox, catppuccin-latte next to
--      catppuccin, the eleven other zenbones-family schemes, ...): no new
--      spec block, only the `M.themes` line. Every block below carries a
--      comment listing the other `:colorscheme` names it ships, so the
--      available set stays readable from this file alone.
--   3. A colorscheme that needs no plugin at all: again only the `M.themes`
--      line. That covers everything Neovim's own runtime ships (habamax,
--      quiet, sorbet, ...) plus the schemes that arrive with plugins this
--      config already installs for a different reason (mini.nvim's
--      minicyan, minispring, ... come from the editing modules).
--
-- `name` has to be the exact string a plugin registers as `:colorscheme
-- <name>` -- several don't match their repo (nightfox.nvim registers
-- `carbonfox`, mcchrish/zenbones.nvim registers `zenwritten`, ...). If it's
-- wrong, the switcher reports "Theme '<name>' failed to load" the moment you
-- pick it, which is the easiest way to find the right string: try the
-- candidate names in `:colorscheme` on the command line first.
--
-- Two themes (material, ayu) mutate plugin state that the base name does not
-- reset on its own, so their switcher entry carries a `before` callback that
-- runs right before `:colorscheme` -- see lua/ui/theme-switcher.lua.
--
-- All of these are `lazy = true` (the project default) rather than eagerly
-- loaded: lazy.nvim has a built-in feature where a colorscheme-providing
-- plugin auto-loads the moment `:colorscheme <name>` is run, even with no
-- other trigger configured. Since lua/ui/theme-switcher.lua already drives
-- every theme switch through `vim.cmd.colorscheme(name)`, that's all the
-- lazy-loading trigger any of these need -- only the one theme actually in
-- use for a given session ever gets loaded, so adding a "whole load" of
-- them here costs startup time proportional to one colorscheme, not N.
--
-- Every entry's own `transparent`-style option is set where the plugin
-- supports one, but none of them are load-bearing for the transparent look
-- itself: lua/ui/theme-switcher.lua's highlight sweep forces every
-- "surface" group transparent afterwards regardless, so a theme with no
-- transparency option (or a slightly different option name than expected)
-- still ends up fully see-through.
-- ============================================================================

return {
	-- ---------------------------------------------------------------------
	-- The original four: monotone, blue-grey/charcoal, closest to the brief
	-- this config was built around. `nordic` stays the first-run default.
	-- ---------------------------------------------------------------------
	{
		"AlexvZyl/nordic.nvim",
		opts = {
			transparent = { bg = true },
			bold_keywords = false,
			italic_style = "normal",
			cursorline = { bold = false, bold_number = true },
			telescope = { style = "flat" },
		},
	},

	{
		"rebelot/kanagawa.nvim",
		opts = {
			compile = true,
			transparent = true,
			dimInactive = true,
			-- "dragon" is Kanagawa's desaturated, low-contrast variant -- wave and
			-- lotus lean noticeably warmer/brighter than the monotone brief asks for.
			background = { dark = "dragon", light = "lotus" },
			colors = {
				theme = { all = { ui = { bg_gutter = "none" } } },
			},
		},
		-- also: :colorscheme kanagawa-wave, kanagawa-lotus (light), kanagawa-dragon
	},

	{ "nyoom-engineering/oxocarbon.nvim" },

	{
		"aktersnurra/no-clown-fiesta.nvim",
		opts = {
			transparent = true,
			styles = {
				comments = { italic = true },
				type = { bold = true },
			},
		},
		-- also: :colorscheme no-clown-fiesta-dark, no-clown-fiesta-dim,
		--       no-clown-fiesta-light (light)
	},

	-- ---------------------------------------------------------------------
	-- The "whole load": broader, more colorful territory than the original
	-- four -- these trade some of the strict monotone brief for variety.
	-- Colorscheme name to pass to `:colorscheme` (or `<leader>up`'s picker
	-- label) is noted per entry since several plugins register a name that
	-- doesn't match the repo. Variants the plugin already ships are listed
	-- in the comment on each block -- they need no spec block of their own.
	-- ---------------------------------------------------------------------

	-- :colorscheme tokyonight
	{
		"folke/tokyonight.nvim",
		opts = {
			style = "moon", -- softer/darker than "storm", less purple than "night"
			transparent = true,
			styles = { sidebars = "transparent", floats = "transparent" },
		},
		-- also: :colorscheme tokyonight-night, tokyonight-storm, tokyonight-day (light)
	},

	-- :colorscheme catppuccin
	{
		"catppuccin/nvim",
		name = "catppuccin",
		opts = {
			flavour = "mocha",
			transparent_background = true,
		},
		-- also: :colorscheme catppuccin-macchiato, catppuccin-frappe,
		--       catppuccin-latte (light), catppuccin-mocha
	},

	-- :colorscheme gruvbox
	{
		"ellisonleao/gruvbox.nvim",
		opts = {
			transparent_mode = true,
			contrast = "hard",
		},
	},

	-- :colorscheme everforest (vimscript plugin, configured via vim.g.*)
	{
		"sainnhe/everforest",
		init = function()
			vim.g.everforest_background = "hard"
			vim.g.everforest_transparent_background = 1
			vim.g.everforest_better_performance = 1
		end,
	},

	-- :colorscheme carbonfox (one variant out of the nightfox.nvim family --
	-- the monotone-leaning one, matching the brief better than the others)
	{
		"EdenEast/nightfox.nvim",
		opts = {
			options = { transparent = true, dim_inactive = true },
		},
		-- also: :colorscheme nightfox, nordfox, terafox, duskfox,
		--       dawnfox (light), dayfox (light)
	},

	-- :colorscheme onedark
	{
		"navarasu/onedark.nvim",
		opts = {
			style = "dark",
			transparent = true,
		},
	},

	-- :colorscheme rose-pine (also rose-pine-moon / rose-pine-dawn)
	{
		"rose-pine/neovim",
		name = "rose-pine",
		opts = {
			variant = "moon",
			styles = { transparency = true },
		},
		-- also: :colorscheme rose-pine-main, rose-pine-moon,
		--       rose-pine-dawn (light)
	},

	-- :colorscheme github_dark_dimmed
	{
		"projekt0n/github-nvim-theme",
		name = "github-theme",
		opts = {
			options = { transparent = true },
		},
		-- also: :colorscheme github_dark, github_dark_default,
		--       github_dark_high_contrast, github_dark_colorblind,
		--       github_light (light), github_light_default, ...
	},

	-- :colorscheme dracula
	{
		"Mofiqul/dracula.nvim",
		opts = {
			transparent_bg = true,
		},
		-- also: :colorscheme dracula-soft
	},

	-- :colorscheme sonokai (vimscript plugin, configured via vim.g.*)
	{
		"sainnhe/sonokai",
		init = function()
			vim.g.sonokai_style = "shusia" -- the most muted/least neon of sonokai's styles
			vim.g.sonokai_transparent_background = 1
			vim.g.sonokai_better_performance = 1
		end,
	},

	-- :colorscheme material (style set via vim.g.material_style before setup;
	-- the base name does *not* reset a style another variant left behind, so
	-- its switcher entry carries a `before` callback that does)
	{
		"marko-cerovac/material.nvim",
		init = function()
			vim.g.material_style = "deep ocean"
		end,
		opts = {
			disable = { background = true },
		},
		-- also: :colorscheme material-darker, material-palenight,
		--       material-oceanic, material-lighter, material
	},

	-- :colorscheme moonfly
	{
		"bluz71/vim-moonfly-colors",
		name = "moonfly",
		init = function()
			vim.g.moonflyNormalFloat = true
		end,
	},

	-- :colorscheme ayu (mirage = the muted middle-ground variant, vs. the
	-- brighter ayu-light or higher-contrast plain ayu-dark)
	{
		"Shatur/neovim-ayu",
		main = "ayu", -- lazy can't derive it from "neovim-ayu" on its own
		opts = {
			mirage = true,
		},
		-- also: :colorscheme ayu-dark, ayu-light (light), ayu-mirage, ayu
		--       (ayu-dark/ayu-light flip the module-wide `mirage` flag, so the
		--       base name's switcher entry resets it in `before`)
	},

	-- :colorscheme vscode
	{
		"Mofiqul/vscode.nvim",
		opts = {
			transparent = true,
			italic_comments = true,
		},
	},

	-- :colorscheme zenwritten (part of the zenbones.nvim family -- arguably
	-- the closest thing on this whole list to the original four in spirit:
	-- deliberately low-color, high-readability, built for exactly this brief)
	{
		"mcchrish/zenbones.nvim",
		dependencies = { "rktjmp/lush.nvim" },
		init = function()
			vim.g.zenwritten_transparent_background = true
		end,
		-- also: :colorscheme zenbones, zenburned, nordbones, kanagawabones,
		--       neobones, tokyobones, seoulbones, rosebones, forestbones,
		--       duckbones, vimbones -- a port of the same low-color philosophy
		--       onto eleven other palettes, all from this one plugin
	},

	-- ---------------------------------------------------------------------
	-- Added afterwards: one spec block each, every one of them still lazy --
	-- see the header. `-- :colorscheme` above each block is what goes into
	-- the switcher's `name` field.
	-- ---------------------------------------------------------------------

	-- :colorscheme gruvbox-material
	{
		"sainnhe/gruvbox-material",
		init = function()
			vim.g.gruvbox_material_background = "hard" -- soft/medium/hard, like gruvbox's contrast
			vim.g.gruvbox_material_foreground = "material"
			vim.g.gruvbox_material_transparent_background = 1
			vim.g.gruvbox_material_better_performance = 1
		end,
	},

	-- :colorscheme edge
	{
		"sainnhe/edge",
		init = function()
			vim.g.edge_transparent_background = 1
			vim.g.edge_better_performance = 1
		end,
	},

	-- :colorscheme nord (a different theme from nordic.nvim above --
	-- 'nord' vs 'nordic', both register their own name)
	{ "shaunsingh/nord.nvim" },

	-- :colorscheme nightfly (the moonfly author's second theme; moonfly is
	-- the green-tinted one, nightfly the blue-tinted one)
	{
		"bluz71/vim-nightfly-guicolors",
		name = "nightfly",
		init = function()
			vim.g.nightflyNormalFloat = true
		end,
	},

	-- :colorscheme iceberg
	{ "cocopon/iceberg.vim" },

	-- :colorscheme seoul256
	{
		"junegunn/seoul256.vim",
		-- also: :colorscheme seoul256-light
	},

	-- :colorscheme jellybeans
	{ "nanotech/jellybeans.vim" },

	-- :colorscheme badwolf
	{
		"sjl/badwolf",
		-- also: :colorscheme goodwolf
	},

	-- :colorscheme molokai (the classic TextMate-Molokai port)
	{ "tomasr/molokai" },

	-- :colorscheme monokai
	{ "sickill/vim-monokai" },

	-- :colorscheme monokai_pro (the Sublime "Monokai Pro" variants)
	{ "phanviet/vim-monokai-pro" },

	-- :colorscheme one_monokai
	{ "cpea2506/one_monokai.nvim" },

	-- :colorscheme hybrid (w0ng's desaturated grey-green take on Tomorrow)
	{ "w0ng/vim-hybrid" },

	-- :colorscheme minimalist
	{ "dikiaap/minimalist" },

	-- :colorscheme one (dark when 'background' is dark, which every switch
	-- forces first; flipping 'background' by hand gives its light variant)
	{ "rakr/vim-one" },

	-- :colorscheme afterglow
	{ "danilo-augusto/vim-afterglow" },

	-- :colorscheme PaperColor (follows 'background', so dark here; note the
	-- capital P and C -- that is the exact name the plugin ships)
	{ "NLKNguyen/papercolor-theme" },

	-- :colorscheme lucius
	{ "jonathanfilip/vim-lucius" },

	-- :colorscheme landscape
	{ "itchyny/landscape.vim" },

	-- :colorscheme night-owl
	{ "haishanh/night-owl.vim" },

	-- :colorscheme neosolarized (needs colorbuddy, declared as a dependency)
	{
		"svrana/neosolarized.nvim",
		dependencies = { "tjdevries/colorbuddy.nvim" },
	},

	-- :colorscheme adwaita (GNOME's Adwaita palette; picks dark/light off
	-- 'background' itself)
	{ "Mofiqul/adwaita.nvim" },

	-- :colorscheme ofirkai
	{
		"ofirgall/ofirkai.nvim",
		-- also: :colorscheme ofirkai-darkblue
	},

	-- :colorscheme codedark (VS Code's Dark+ palette)
	{ "tomasiser/vim-code-dark" },

	-- :colorscheme tender
	{ "jacoborus/tender.vim" },

	-- :colorscheme srcery
	{ "srcery-colors/srcery-vim" },

	-- :colorscheme alduin
	{ "AlessandroYorba/Alduin" },

	-- :colorscheme despacio
	{ "AlessandroYorba/Despacio" },

	-- :colorscheme gotham
	{
		"whatyouhide/vim-gotham",
		-- also: :colorscheme gotham256
	},

	-- :colorscheme gruvbox8 (gruvbox's fast vimscript port, three contrasts)
	{
		"lifepillar/vim-gruvbox8",
		-- also: :colorscheme gruvbox8_hard, gruvbox8_soft
	},

	-- :colorscheme oh-lucy
	{
		"yazeed1s/oh-lucy.nvim",
		-- also: :colorscheme oh-lucy-evening
	},

	-- :colorscheme blue-moon (kyazdani42's darker, bluer base16-ish scheme)
	{ "kyazdani42/blue-moon" },

	-- :colorscheme quantum
	{ "tyrannicaltoucan/vim-quantum" },

	-- :colorscheme darcula (JetBrains Darcula; note: a *different* plugin
	-- and colorscheme name from dracula.nvim above)
	{ "doums/darcula" },

	-- :colorscheme base16-default-dark (and ~430 more -- RRethY/nvim-base16
	-- ships every base16 scheme as its own `base16-*` colorscheme file).
	-- Only a curated dark-leaning selection is wired into the switcher;
	-- to add another, list its name (the file name minus `.vim`) in M.themes.
	{ "RRethY/nvim-base16" },
}
