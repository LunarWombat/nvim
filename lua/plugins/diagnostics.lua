-- ============================================================================
-- plugins/diagnostics.lua
--
-- The diagnostics *look* (signs, virtual text/lines, floats, underline) is
-- configured natively in lua/lsp/init.lua via vim.diagnostic.config -- no
-- plugin needed for that part, Neovim's own diagnostic API already covers
-- it. Trouble is only responsible for the *panel*: a persistent, filterable,
-- searchable list view over diagnostics/references/quickfix/loclist.
-- ============================================================================

return {
	{
		"folke/trouble.nvim",
		cmd = "Trouble",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		keys = {
			{ "<leader>xx", "<cmd>Trouble diagnostics toggle<CR>", desc = "Workspace diagnostics" },
			{ "<leader>bb", "<cmd>Trouble diagnostics toggle filter.buf=0<CR>", desc = "Buffer diagnostics" },
			{ "<leader>xs", "<cmd>Trouble symbols toggle focus=false<CR>", desc = "Symbols outline" },
			{ "<leader>xl", "<cmd>Trouble loclist toggle<CR>", desc = "Location list" },
			{ "<leader>xq", "<cmd>Trouble qflist toggle<CR>", desc = "Quickfix list" },
			{ "<leader>xr", "<cmd>Trouble lsp_references toggle<CR>", desc = "LSP references" },
		},
		opts = {
			focus = true,
			warn_no_results = false,
			-- Inside the Trouble window: `/` filters the current list by text,
			-- `s` cycles severity filters, `q`/<esc> close. See :h trouble.txt.
		},
	},
}
