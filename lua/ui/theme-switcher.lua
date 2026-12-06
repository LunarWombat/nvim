-- ============================================================================
-- ui/theme-switcher.lua
--
-- Cycles between the colorschemes declared in lua/plugins/theme.lua, persists
-- the choice across sessions, and applies a consistent transparency + muted-
-- rainbow-delimiter pass on top of whichever one is active -- so every theme,
-- including ones without a native "transparent" option of their own, ends up
-- equally Hyprland-blur-friendly and equally monotone.
--
-- ADDING A THEME means adding one line to `M.themes` below (plus a plugin
-- spec in lua/plugins/theme.lua only when the theme needs a plugin that
-- isn't installed yet -- see that file's header for all three cases):
--
--     { name = "<colorscheme-name>", label = "What to call it" },
--
-- `name` is the exact string `:colorscheme <name>` takes; `label` is what
-- the `<leader>up` picker shows. An optional third field, `before`, is a
-- function run immediately before the switch for the rare theme that needs
-- a one-line reset (material re-pinning its style, no-clown-fiesta re-
-- pinning its palette) -- see the two entries that use it below.
--
-- Transparency is not trusted to each plugin: after every `:colorscheme`
-- (and every `WinEnter`/`InsertEnter`, so newly-opened plugin floats get
-- caught too) an autocommand sweeps every defined highlight group and
-- clears the background of anything that is window chrome or a float. One
-- exception, below: a *light* colorscheme is left opaque and instead has
-- its blanked-out surfaces refilled, because a dark terminal behind a light
-- theme's dark text is simply unreadable.
-- ============================================================================

local M = {}

-- Grouped the same way lua/plugins/theme.lua is. `before` is optional; see
-- the file header.
M.themes = {
	-- ---------------------------------------------------------------------
	-- The original four and the variants their plugins already ship.
	-- ---------------------------------------------------------------------
	{ name = "nordic", label = "Nordic (default)" },
	{ name = "kanagawa", label = "Kanagawa Dragon" },
	{ name = "kanagawa-wave", label = "Kanagawa Wave" },
	{ name = "kanagawa-lotus", label = "Kanagawa Lotus (light)" },
	{ name = "oxocarbon", label = "Oxocarbon" },
	{
		-- the base name keeps whatever palette a variant left behind, so
		-- re-pin the configured one first
		name = "no-clown-fiesta",
		label = "No Clown Fiesta",
		before = function()
			pcall(function()
				require("no-clown-fiesta").setup({
					theme = "dark",
					transparent = true,
					styles = { comments = { italic = true }, type = { bold = true } },
				})
			end)
		end,
	},
	{ name = "no-clown-fiesta-dim", label = "No Clown Fiesta (dim)" },
	{ name = "no-clown-fiesta-light", label = "No Clown Fiesta (light)" },

	-- ---------------------------------------------------------------------
	-- The "whole load" -- the original extended list, now with every
	-- variant the same plugins ship.
	-- ---------------------------------------------------------------------
	{ name = "tokyonight", label = "Tokyonight (Moon)" },
	{ name = "tokyonight-night", label = "Tokyonight Night" },
	{ name = "tokyonight-storm", label = "Tokyonight Storm" },
	{ name = "tokyonight-day", label = "Tokyonight Day (light)" },
	{ name = "catppuccin", label = "Catppuccin Mocha" },
	{ name = "catppuccin-macchiato", label = "Catppuccin Macchiato" },
	{ name = "catppuccin-frappe", label = "Catppuccin Frappe" },
	{ name = "catppuccin-latte", label = "Catppuccin Latte (light)" },
	{ name = "gruvbox", label = "Gruvbox (hard)" },
	{ name = "everforest", label = "Everforest" },
	{ name = "carbonfox", label = "Carbonfox" },
	{ name = "nightfox", label = "Nightfox" },
	{ name = "nordfox", label = "Nordfox" },
	{ name = "terafox", label = "Terafox" },
	{ name = "duskfox", label = "Duskfox" },
	{ name = "dawnfox", label = "Dawnfox (light)" },
	{ name = "dayfox", label = "Dayfox (light)" },
	{ name = "onedark", label = "Onedark" },
	{ name = "rose-pine", label = "Rose Pine (Moon)" },
	{ name = "rose-pine-main", label = "Rose Pine (Main)" },
	{ name = "rose-pine-dawn", label = "Rose Pine Dawn (light)" },
	{ name = "github_dark_dimmed", label = "GitHub Dark Dimmed" },
	{ name = "github_dark", label = "GitHub Dark" },
	{ name = "github_dark_default", label = "GitHub Dark Default" },
	{ name = "github_dark_high_contrast", label = "GitHub Dark High Contrast" },
	{ name = "github_light", label = "GitHub Light (light)" },
	{ name = "dracula", label = "Dracula" },
	{ name = "dracula-soft", label = "Dracula Soft" },
	{ name = "sonokai", label = "Sonokai (Shusia)" },
	{
		-- material variants rewrite vim.g.material_style and the base name
		-- never puts it back
		name = "material",
		label = "Material (Deep Ocean)",
		before = function()
			vim.g.material_style = "deep ocean"
		end,
	},
	{ name = "material-darker", label = "Material Darker" },
	{ name = "material-palenight", label = "Material Palenight" },
	{ name = "material-oceanic", label = "Material Oceanic" },
	{ name = "material-lighter", label = "Material Lighter (light)" },
	{ name = "moonfly", label = "Moonfly" },
	{
		-- ayu-dark/ayu-light flip the module-wide `mirage` flag off
		name = "ayu",
		label = "Ayu Mirage",
		before = function()
			pcall(function()
				require("ayu.config").mirage = true
			end)
		end,
	},
	{ name = "ayu-dark", label = "Ayu Dark" },
	{ name = "ayu-light", label = "Ayu Light (light)" },
	{ name = "vscode", label = "VS Code Dark" },
	{ name = "zenwritten", label = "Zenwritten" },
	{ name = "zenbones", label = "Zenbones" },
	{ name = "zenburned", label = "Zenburned" },
	{ name = "nordbones", label = "Nordbones" },
	{ name = "kanagawabones", label = "Kanagawabones" },
	{ name = "neobones", label = "Neobones" },
	{ name = "tokyobones", label = "Tokyobones" },
	{ name = "seoulbones", label = "Seoulbones" },
	{ name = "rosebones", label = "Rosebones" },
	{ name = "forestbones", label = "Forestbones" },
	{ name = "duckbones", label = "Duckbones" },
	{ name = "vimbones", label = "Vimbones (light)" },

	-- ---------------------------------------------------------------------
	-- Standalone plugins added later: one spec block each in
	-- lua/plugins/theme.lua, one line each here.
	-- ---------------------------------------------------------------------
	{ name = "gruvbox-material", label = "Gruvbox Material (hard)" },
	{ name = "edge", label = "Edge" },
	{ name = "nord", label = "Nord" },
	{ name = "nightfly", label = "Nightfly" },
	{ name = "iceberg", label = "Iceberg" },
	{ name = "seoul256", label = "Seoul256" },
	{ name = "seoul256-light", label = "Seoul256 Light (light)" },
	{ name = "jellybeans", label = "Jellybeans" },
	{ name = "badwolf", label = "Badwolf" },
	{ name = "goodwolf", label = "Goodwolf" },
	{ name = "molokai", label = "Molokai" },
	{ name = "monokai", label = "Monokai" },
	{ name = "monokai_pro", label = "Monokai Pro" },
	{ name = "one_monokai", label = "One Monokai" },
	{ name = "hybrid", label = "Hybrid" },
	{ name = "minimalist", label = "Minimalist" },
	{ name = "one", label = "Vim One" },
	{ name = "afterglow", label = "Afterglow" },
	{ name = "PaperColor", label = "PaperColor" },
	{ name = "lucius", label = "Lucius" },
	{ name = "landscape", label = "Landscape" },
	{ name = "night-owl", label = "Night Owl" },
	{ name = "neosolarized", label = "Neo Solarized" },
	{ name = "adwaita", label = "Adwaita" },
	{ name = "ofirkai", label = "Ofirkai" },
	{ name = "ofirkai-darkblue", label = "Ofirkai Dark Blue" },
	{ name = "codedark", label = "Code Dark" },
	{ name = "tender", label = "Tender" },
	{ name = "srcery", label = "Srcery" },
	{ name = "alduin", label = "Alduin" },
	{ name = "despacio", label = "Despacio" },
	{ name = "gotham", label = "Gotham" },
	{ name = "gotham256", label = "Gotham 256" },
	{ name = "gruvbox8", label = "Gruvbox8" },
	{ name = "gruvbox8_hard", label = "Gruvbox8 (hard)" },
	{ name = "gruvbox8_soft", label = "Gruvbox8 (soft)" },
	{ name = "oh-lucy", label = "OH Lucy" },
	{ name = "oh-lucy-evening", label = "OH Lucy Evening" },
	{ name = "blue-moon", label = "Blue Moon" },
	{ name = "quantum", label = "Quantum" },
	{ name = "darcula", label = "Darcula" },

	-- ---------------------------------------------------------------------
	-- RRethY/nvim-base16: one plugin, ~430 colorschemes, all named
	-- `base16-<something>`. This is a curated dark-leaning slice -- to add
	-- another, copy a line from lua/plugins/theme.lua's base16 comment
	-- (the file name under colors/ minus `.vim`) and add it here.
	-- ---------------------------------------------------------------------
	{ name = "base16-default-dark", label = "Base16 Default Dark" },
	{ name = "base16-oceanicnext", label = "Base16 Oceanic Next" },
	{ name = "base16-materia", label = "Base16 Materia" },
	{ name = "base16-eighties", label = "Base16 Eighties" },
	{ name = "base16-ashes", label = "Base16 Ashes" },
	{ name = "base16-classic-dark", label = "Base16 Classic Dark" },
	{ name = "base16-eva-dim", label = "Base16 Eva Dim" },
	{ name = "base16-mocha", label = "Base16 Mocha" },
	{ name = "base16-seti", label = "Base16 Seti" },
	{ name = "base16-snazzy", label = "Base16 Snazzy" },
	{ name = "base16-chalk", label = "Base16 Chalk" },
	{ name = "base16-outrun-dark", label = "Base16 Outrun Dark" },
	{ name = "base16-horizon-dark", label = "Base16 Horizon Dark" },
	{ name = "base16-ia-dark", label = "Base16 IA Dark" },
	{ name = "base16-eldritch", label = "Base16 Eldritch" },
	{ name = "base16-oslo", label = "Base16 Oslo" },
	{ name = "base16-primer-dark-dimmed", label = "Base16 Primer Dark Dimmed" },
	{ name = "base16-railscasts", label = "Base16 Railscasts" },
	{ name = "base16-rebecca", label = "Base16 Rebecca" },
	{ name = "base16-solarized-dark", label = "Base16 Solarized Dark" },
	{ name = "base16-tomorrow-night", label = "Base16 Tomorrow Night" },
	{ name = "base16-silk-dark", label = "Base16 Silk Dark" },
	{ name = "base16-porple", label = "Base16 Porple" },
	{ name = "base16-london", label = "Base16 London (light)" },
	{ name = "base16-gruber", label = "Base16 Gruber" },
	{ name = "base16-selenized-black", label = "Base16 Selenized Black" },
	{ name = "base16-sequoia-monochrome-dark", label = "Base16 Sequoia Monochrome" },
	{ name = "base16-neovim-dark", label = "Base16 Neovim Dark" },
	{ name = "base16-flexoki-dark", label = "Base16 Flexoki Dark" },
	{ name = "base16-charcoal-dark", label = "Base16 Charcoal Dark" },
	{ name = "base16-one-light", label = "Base16 One Light (light)" },

	-- ---------------------------------------------------------------------
	-- Neovim's own runtime colorschemes and the ones that come with plugins
	-- this config already installs -- no spec block needed for any of these,
	-- they are on runtimepath from the moment Neovim starts.
	-- ---------------------------------------------------------------------
	{ name = "habamax", label = "Habamax (runtime)" },
	{ name = "quiet", label = "Quiet (runtime)" },
	{ name = "sorbet", label = "Sorbet (runtime)" },
	{ name = "industry", label = "Industry (runtime)" },
	{ name = "lunaperche", label = "Lunaperche (runtime)" },
	{ name = "retrobox", label = "Retrobox (runtime)" },
	{ name = "unokai", label = "Unokai (runtime)" },
	{ name = "minicyan", label = "Mini Cyan (mini.nvim)" },
	{ name = "minischeme", label = "Mini Scheme (mini.nvim)" },
	{ name = "minispring", label = "Mini Spring (mini.nvim)" },
	{ name = "miniautumn", label = "Mini Autumn (mini.nvim)" },
	{ name = "minisummer", label = "Mini Summer (mini.nvim)" },
	{ name = "miniwinter", label = "Mini Winter (mini.nvim)" },
}

local state_file = vim.fn.stdpath("state") .. "/nvim-theme.json"

local function read_saved_theme()
	local ok, lines = pcall(vim.fn.readfile, state_file)
	if not ok or not lines or #lines == 0 then
		return nil
	end

	local ok2, decoded = pcall(vim.json.decode, table.concat(lines, "\n"))
	if ok2 and decoded and decoded.name then
		return decoded.name
	end

	return nil
end

local function save_theme(name)
	pcall(vim.fn.writefile, { vim.json.encode({ name = name }) }, state_file)
end

local function entry_for(name)
	for _, t in ipairs(M.themes) do
		if t.name == name then
			return t
		end
	end
	return nil
end

local function current_index()
	local current = vim.g.colors_name
	for i, t in ipairs(M.themes) do
		if t.name == current then
			return i
		end
	end
	return 1
end

local KEEP_OPAQUE = { "Sel", "Visual", "Search", "^MatchParen$", "Sbar", "Thumb" }

local CLEAR_PATTERNS = {
	"^Normal$",
	"^NormalNC$",
	"Normal$",
	"Float",
	"Border",
	"^Pmenu$",
	"^WinBar",
	"^TabLine$",
	"^StatusLine$",
	"^StatusLineNC$",
	"^SignColumn$",
	"^VertSplit$",
	"^WinSeparator$",
	"^Folded$",
	"^FoldColumn$",
	"^LineNr",
	"^CursorLineNr$",
	"^EndOfBuffer$",
	"^MsgArea$",
	"^BlinkCmp",
}

local function should_clear(name)
	for _, pat in ipairs(KEEP_OPAQUE) do
		if name:find(pat) then
			return false
		end
	end

	for _, pat in ipairs(CLEAR_PATTERNS) do
		if name:find(pat) then
			return true
		end
	end

	return false
end

local function get_hl(name)
	local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = name, link = false })
	if ok and hl then
		return hl
	end
	return {}
end

-- 0..1 perceived brightness of a highlight color
local function luminance(color)
	if not color then
		return nil
	end
	local r = bit.band(bit.rshift(color, 16), 0xFF)
	local g = bit.band(bit.rshift(color, 8), 0xFF)
	local b = bit.band(color, 0xFF)
	return (0.2126 * r + 0.7152 * g + 0.0722 * b) / 255
end

-- Is the active colorscheme a light one? Asked *after* it has loaded.
-- Normal is the obvious source, but a light theme with its own transparent
-- option has no Normal background to look at -- so fall back to the surface
-- groups those options never touch, and finally to the foreground (dark text
-- means a light theme, and vice versa).
local function scheme_is_light()
	for _, group in ipairs({ "Normal", "Pmenu", "CursorLine", "Visual" }) do
		local l = luminance(get_hl(group).bg)
		if l then
			return l > 0.55
		end
	end

	local l = luminance(get_hl("Normal").fg)
	if l then
		return l < 0.45
	end

	return false
end

-- The light-theme counterpart of the transparency sweep: rather than taking
-- backgrounds away (dark terminal behind light-theme text = unreadable), put
-- a light surface back on every group the sweep would otherwise have
-- cleared, but only where the theme's own transparency option left a hole.
local function fill_light_surfaces()
	local source
	for _, group in ipairs({ "Normal", "Pmenu", "CursorLine", "Visual" }) do
		local bg = get_hl(group).bg
		if bg and (luminance(bg) or 0) > 0.55 then
			source = bg
			break
		end
	end
	source = source or 0xf5f5f5

	for name in pairs(vim.api.nvim_get_hl(0, {})) do
		if should_clear(name) then
			local hl = get_hl(name)
			if hl.bg == nil then
				hl.bg = source
				pcall(vim.api.nvim_set_hl, 0, name, hl)
			end
		end
	end
end

local function clear_surfaces()
	for name in pairs(vim.api.nvim_get_hl(0, {})) do
		if should_clear(name) then
			local hl = get_hl(name)
			if hl then
				hl.bg = nil
				pcall(vim.api.nvim_set_hl, 0, name, hl)
			end
		end
	end
end

-- The muted "rainbow" for rainbow-delimiters: one blue-grey ramp on dark
-- backgrounds, a mirrored, darker one on light.
local RAMP_DARK = { "#565f73", "#69738a", "#7c86a1", "#8fa0b8", "#a3b3c7" }
local RAMP_LIGHT = { "#343c52", "#454e63", "#565f73", "#69738a", "#7c86a1" }

local function refresh_lualine()
	vim.schedule(function()
		pcall(function()
			require("ui.lualine").refresh()
		end)
	end)
end

local function apply_overrides()
	local light = scheme_is_light()

	if light then
		fill_light_surfaces()
	else
		clear_surfaces()
	end

	local ramp = light and RAMP_LIGHT or RAMP_DARK
	for i, color in ipairs(ramp) do
		pcall(vim.api.nvim_set_hl, 0, "RainbowDelimiterMuted" .. i, { fg = color })
	end
end

function M.apply(name, opts)
	opts = opts or {}

	local entry = entry_for(name)

	-- Start every switch from 'background=dark': several themes pick a light
	-- or dark variant off that option, and without this they would inherit
	-- whatever the previous theme left behind. Light themes set it back
	-- themselves while loading.
	vim.o.background = "dark"

	if entry and entry.before then
		pcall(entry.before)
	end

	local ok = pcall(vim.cmd.colorscheme, name)
	if not ok then
		vim.notify("Theme '" .. name .. "' failed to load", vim.log.levels.ERROR)
		return
	end

	-- A few plugins hard-code their base name instead of the variant's
	-- (no-clown-fiesta does); the switcher's cycle reads this to know where
	-- it is, so pin it to what was actually asked for.
	vim.g.colors_name = name

	apply_overrides()
	refresh_lualine()
	save_theme(name)

	if not opts.silent then
		vim.notify("Theme: " .. name, vim.log.levels.INFO)
	end
end

function M.cycle(step)
	local idx = current_index()
	local n = #M.themes
	local next_idx = ((idx - 1 + step) % n) + 1
	M.apply(M.themes[next_idx].name)
end

function M.pick()
	local labels = {}
	for _, t in ipairs(M.themes) do
		table.insert(labels, t.label)
	end

	vim.ui.select(labels, { prompt = "Colorscheme" }, function(_, idx)
		if idx then
			M.apply(M.themes[idx].name)
		end
	end)
end

function M.setup()
	vim.o.background = "dark"

	vim.api.nvim_create_autocmd({ "ColorScheme", "WinEnter", "InsertEnter" }, {
		group = vim.api.nvim_create_augroup("ThemeOverrides", { clear = true }),
		callback = function()
			apply_overrides()
			refresh_lualine()
		end,
	})

	local saved = read_saved_theme() or M.themes[1].name
	M.apply(saved, { silent = true })

	vim.api.nvim_create_user_command("ThemeNext", function()
		M.cycle(1)
	end, {})
	vim.api.nvim_create_user_command("ThemePrev", function()
		M.cycle(-1)
	end, {})
	vim.api.nvim_create_user_command("ThemePick", M.pick, {})

	vim.keymap.set("n", "<leader>uc", function()
		M.cycle(1)
	end, { desc = "Next colorscheme" })
	vim.keymap.set("n", "<leader>uC", function()
		M.cycle(-1)
	end, { desc = "Previous colorscheme" })
	vim.keymap.set("n", "<leader>up", M.pick, { desc = "Pick colorscheme" })
end

return M
