local M = {}

-- Strips bg from the *content* highlight groups lualine generates for
-- sections b/c/x/y, without touching lualine_a_*/lualine_z_*. Those
-- also cover the mode/location pill's separator-blend groups, and
-- clearing them breaks the rounded caps — the round separator glyph
-- needs a real adjacent color to render as a smooth pill, not "none".
local function clear_middle_only()
	for name in pairs(vim.api.nvim_get_hl(0, {})) do
		if name:match("^lualine_[bcxy]_.+") then
			local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = name, link = false })
			if ok and hl then
				hl.bg = nil
				pcall(vim.api.nvim_set_hl, 0, name, hl)
			end
		end
	end
	vim.api.nvim_set_hl(0, "StatusLine", { bg = "NONE" })
	vim.api.nvim_set_hl(0, "StatusLineNC", { bg = "NONE" })
end

function M.setup()
	local components = require("ui.statusline-components")
	require("lualine").setup({
		options = {
			theme = "auto",
			globalstatus = true,
			component_separators = "",
			section_separators = "",
			disabled_filetypes = {
				statusline = { "oil" },
				winbar = { "oil" },
			},
		},
		sections = {
			lualine_a = {
				{
					"mode",
					separator = { left = "", right = "" },
					padding = { left = 1, right = 1 },
				},
			},
			lualine_b = { "branch", "diff" },
			lualine_c = { { "diagnostics" }, { "filename", path = 1 } },
			lualine_x = { components.lsp_progress, components.macro_recording, "encoding", "filetype" },
			lualine_z = {
				{
					"location",
					separator = { left = "", right = "" },
					padding = { left = 1, right = 1 },
				},
			},
		},
		inactive_sections = {
			lualine_a = {},
			lualine_b = {},
			lualine_c = { { "filename", path = 1 } },
			lualine_x = { "encoding", "filetype" },
			lualine_y = {},
			lualine_z = {},
		},
	})
	clear_middle_only()
end

function M.refresh()
	clear_middle_only()
	pcall(function()
		require("lualine").refresh()
	end)
end

-- Re-sweep whenever lualine is likely to have minted a *new*
-- lualine_[bcxy]_* group our last sweep never saw: a mode visited
-- for the first time, or a diagnostic severity appearing for the
-- first time. vim.schedule so we run after lualine's own redraw for
-- that same event, not before it. This never touches lualine_a_*/
-- lualine_z_*, so it can't affect the pill separators.
local koi_lualine_group = vim.api.nvim_create_augroup("koi_lualine_transparency", { clear = true })
vim.api.nvim_create_autocmd({ "ModeChanged", "DiagnosticChanged" }, {
	group = koi_lualine_group,
	callback = function()
		vim.schedule(clear_middle_only)
	end,
})

return M
