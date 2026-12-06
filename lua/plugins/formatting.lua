-- ============================================================================
-- plugins/formatting.lua
--
-- Split deliberately: most linting for this config's languages already
-- happens through LSP diagnostics (rust-analyzer+clippy, clangd+clang-tidy,
-- lua_ls) -- nvim-lint below is only wired up for the one target language
-- whose LSP doesn't already provide it (Bash, via shellcheck).
-- ============================================================================
return {
	{
		"stevearc/conform.nvim",
		event = { "BufWritePre" },
		cmd = "ConformInfo",
		keys = {
			{
				"<leader>cf",
				function()
					require("conform").format({ async = true, lsp_format = "fallback" })
				end,
				desc = "Format buffer",
			},
		},
		opts = {
			formatters_by_ft = {
				rust = { "rustfmt" },
				lua = { "stylua" },
				c = { "clang_format" },
				cpp = { "clang_format" },
				zig = { "zigfmt" },
				toml = { "taplo" },
				json = { "jq" },
				jsonc = { "jq" },
				yaml = { "yamlfmt" },
				sh = { "shfmt" },
				bash = { "shfmt" },
				markdown = { "prettier" },
			},
			formatters = {
				shfmt = { prepend_args = { "-i", "4", "-ci" } },
				-- stylua v2+ stopped respecting .styluaignore by default when fed
				-- via --stdin-filepath (which is how conform calls it). This flag
				-- restores that behaviour.
				--stylua = { prepend_args = { "--respect-ignores" } },
				rustfmt = {
					options = {
						nightly = true,
					},
				},
			},
			format_on_save = function(bufnr)
				if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
					return
				end
				return { timeout_ms = 2000, lsp_format = "fallback" }
			end,
		},
	},
	{
		"mfussenegger/nvim-lint",
		event = { "BufReadPost", "BufWritePost" },
		config = function()
			local lint = require("lint")
			lint.linters_by_ft = {
				sh = { "shellcheck" },
				bash = { "shellcheck" },
			}
			vim.api.nvim_create_autocmd({ "BufWritePost", "BufReadPost", "InsertLeave" }, {
				group = vim.api.nvim_create_augroup("NvimLint", { clear = true }),
				callback = function()
					lint.try_lint()
				end,
			})
		end,
	},
}
