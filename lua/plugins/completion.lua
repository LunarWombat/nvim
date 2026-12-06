-- ============================================================================
-- plugins/completion.lua
-- ============================================================================

return {
	{
		"saghen/blink.cmp",
		version = "1.*", -- pin to the stable v1 line; v2 is under active development with breaking changes
		event = "InsertEnter",
		dependencies = { "rafamadriz/friendly-snippets" },
		opts = {
			keymap = {
				preset = "super-tab", -- <Tab>/<S-Tab> cycle, <CR> accepts, <C-e> dismiss: matches Rider/VS Code muscle memory
			},
			appearance = {
				nerd_font_variant = "mono",
				use_nvim_cmp_as_default = false, -- keep blink's own denser, icon-forward menu rather than imitating nvim-cmp
			},
			completion = {
				documentation = { auto_show = true, auto_show_delay_ms = 200 },
				menu = {
					border = "rounded",
					draw = {
						columns = {
							{ "kind_icon" },
							{ "label", "label_description", gap = 1 },
							{ "source_name" },
						},
					},
				},
				ghost_text = { enabled = true },
			},
			signature = {
				enabled = true,
				window = { border = "rounded" },
			},
			sources = {
				default = { "lsp", "path", "snippets", "buffer" },
			},
			-- Prefers the SIMD Rust matcher (frizbee) for speed and typo
			-- resistance, falls back to the pure-Lua implementation with a
			-- warning if no prebuilt binary is available for the platform.
			fuzzy = { implementation = "prefer_rust_with_warning" },
		},
	},
}
