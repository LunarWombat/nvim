-- ============================================================================
-- plugins/explorer.lua
--
-- Oil.nvim is the primary (and only) file explorer -- see DOCUMENTATION.md
-- ("File Explorer") for the full case against a traditional sidebar tree
-- (neo-tree.nvim / nvim-tree.lua). Replaces netrw entirely (netrw is
-- disabled in lua/config/lazy.lua's performance.rtp.disabled_plugins).
-- ============================================================================

return {
	{
		"stevearc/oil.nvim",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		lazy = false, -- default_file_explorer needs Oil available before the first directory buffer opens
		keys = {
			{
				"-",
				function()
					require("oil").open()
				end,
				desc = "Open parent directory (Oil)",
			},
			{
				"<leader>e",
				function()
					require("oil").open_float()
				end,
				desc = "Open Oil (floating)",
			},
		},
		opts = {
			default_file_explorer = true,
			view_options = {
				show_hidden = true,
				is_hidden_file = function(name, bufnr)
					if name == "../" then
						return false
					end
					return name:match("^%.") ~= nil
				end,
			},
			float = {
				padding = 2,
				border = "rounded",
				override = function(conf)
					local width = math.min(90, vim.o.columns - 4)
					local height = math.min(30, vim.o.lines - 4)
					conf.width = width
					conf.height = height
					conf.row = math.floor((vim.o.lines - height) / 2)
					conf.col = math.floor((vim.o.columns - width) / 2)
					return conf
				end,
			},
			win_options = { signcolumn = "yes:2" },
			keymaps = {
				["g?"] = "actions.show_help",
				["<CR>"] = "actions.select",
				["<C-v>"] = "actions.select_vsplit",
				["<C-s>"] = "actions.select_split",
				["<C-p>"] = "actions.preview",
				["<C-c>"] = "actions.close",
				["-"] = "actions.parent",
				["_"] = "actions.open_cwd",
				["~"] = "actions.tcd",
				["gs"] = "actions.change_sort",
				["gx"] = "actions.open_external",
				["g."] = "actions.toggle_hidden",
				["g\\"] = "actions.toggle_trash",
			},
		},
	},
}
