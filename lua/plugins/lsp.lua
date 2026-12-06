-- ============================================================================
-- plugins/lsp.lua
--
-- Plugin declarations only. All the actual configuration -- diagnostic
-- setup, capability wiring, per-server settings, LspAttach keymaps -- lives
-- in lua/lsp/init.lua and lua/lsp/servers/*.lua so this file stays a short,
-- readable manifest of *what* is installed.
-- ============================================================================

return {
	{
		"mason-org/mason.nvim",
		cmd = "Mason",
		build = ":MasonUpdate",
		opts = { ui = { border = "rounded" } },
	},

	{
		-- This one plugin's `config` function is the trigger for the entire LSP
		-- stack (see lua/lsp/init.lua): it depends on everything else needing
		-- to already be on runtimepath, so it's the natural place to hang the
		-- setup call off of.
		"mason-org/mason-lspconfig.nvim",
		event = { "BufReadPre", "BufNewFile" },
		dependencies = {
			"mason-org/mason.nvim",
			"neovim/nvim-lspconfig", -- supplies default per-server configs consumed by vim.lsp.config; never .setup() directly
			"WhoIsSethDaniel/mason-tool-installer.nvim",
			"b0o/schemastore.nvim", -- JSON/YAML schema catalog for jsonls/yamlls
			"SmiteshP/nvim-navic", -- winbar breadcrumbs, see lua/lsp/init.lua LspAttach
		},
		config = function()
			require("lsp").setup()
		end,
	},
}
