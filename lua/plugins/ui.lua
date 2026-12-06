-- ============================================================================
-- plugins/ui.lua
-- Statusline, tabline, notifications/utilities, discoverable keymaps.
-- ============================================================================

return {
	{
		"nvim-lualine/lualine.nvim",
		event = "VeryLazy",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		config = function()
			require("ui.lualine").setup()
		end,
	},

	{
		"akinsho/bufferline.nvim",
		enabled = false,
		event = "VeryLazy",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		keys = {
			{ "<S-Tab>", "<cmd>BufferLineCyclePrev<CR>", desc = "Previous buffer tab" },
			{ "<Tab>", "<cmd>BufferLineCycleNext<CR>", desc = "Next buffer tab" },
			{ "<leader>bp", "<cmd>BufferLineTogglePin<CR>", desc = "Pin buffer" },
			{ "<leader>bo", "<cmd>BufferLineCloseOthers<CR>", desc = "Close other buffers" },
		},
		opts = {
			options = {
				mode = "buffers",
				separator_style = "thin",
				diagnostics = "nvim_lsp",
				always_show_bufferline = true,
				offsets = {
					{ filetype = "oil", text = "Explorer", highlight = "Directory", separator = true },
				},
			},
		},
	},

	{
		-- A cohesive grab-bag of small QoL modules that each replace a
		-- would-be separate plugin: notifier (nvim-notify), indent (indent-
		-- blankline), statuscolumn (a hand-rolled 'statuscolumn' expression),
		-- bigfile/quickfile (safety nets for huge/binary files), words (LSP
		-- reference highlighting + [[ ]] jump), and a floating terminal.
		-- Deliberately NOT enabled: dashboard (a splash screen with no
		-- functional value over opening straight into your last file) and
		-- picker/explorer (Telescope and Oil already own those jobs).
		"folke/snacks.nvim",
		priority = 1000,
		lazy = false,
		opts = {
			bigfile = { enabled = true },
			quickfile = { enabled = true },
			notifier = { enabled = true, timeout = 3000, style = "compact" },
			statuscolumn = { enabled = true },
			indent = {
				enabled = true,
				indent = { char = "|", only_scope = false, only_current = false },
				scope = { char = "|", underline = false },
				animate = { enabled = false }, -- static guides -- see "no gimmicks" in DOCUMENTATION.md
			},
			words = { enabled = true },
			scope = { enabled = true },
			terminal = { enabled = true },
			styles = {
				terminal = { border = "rounded", width = 0.85, height = 0.75 },
			},
		},
		keys = {
			{
				"<leader>tt",
				function()
					require("snacks").terminal()
				end,
				desc = "Toggle floating terminal",
			},
			{
				"<leader>un",
				function()
					require("snacks").notifier.hide()
				end,
				desc = "Dismiss notifications",
			},
		},
		-- Note: `words` intentionally has no explicit jump keymap here. `]]`/`[[`
		-- are native Vim section-jump motions and are left alone; `words` still
		-- does its main job -- auto-highlighting every reference to the symbol
		-- under the cursor -- purely passively, with no keybinding required.
	},

	{
		"folke/which-key.nvim",
		event = "VeryLazy",
		opts = {
			preset = "modern",
			icons = { mappings = true },
			spec = {
				{ "<leader>f", group = "Find" },
				{ "<leader>g", group = "Git" },
				{ "<leader>c", group = "Code" },
				{ "<leader>h", group = "Harpoon" },
				{ "<leader>b", group = "Buffer" },
				{ "<leader>s", group = "Split / Search & Replace" },
				{ "<leader>t", group = "Terminal" },
				{ "<leader>u", group = "UI toggles / Theme" },
				{ "<leader>x", group = "Diagnostics (Trouble)" },
			},
		},
	},
}
