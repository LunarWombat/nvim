-- ============================================================================
-- plugins/treesitter.lua
-- ============================================================================

-- Parsers to install. Parser names are not always filetype names, so the
-- filetypes that trigger attach are listed separately below.
local languages = {
	"rust",
	"lua",
	"luadoc",
	"c",
	"cpp",
	"zig",
	"toml",
	"markdown",
	"markdown_inline",
	"json",
	"jsonc",
	"yaml",
	"bash",
	"query",
	"vim",
	"vimdoc",
	"regex",
	"diff",
	"gitcommit",
	"git_config",
}

-- Filetypes that attach treesitter: every parser name that is also a
-- filetype, plus filetypes whose name differs from their parser.
local filetypes = vim.list_extend(vim.deepcopy(languages), {
	"sh", -- bash
	"zsh", -- bash
	"help", -- vimdoc
	"gitconfig", -- git_config
})

return {
	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		build = ":TSUpdate",
		lazy = false,
		config = function()
			require("nvim-treesitter").setup({
				install_dir = vim.fn.stdpath("data") .. "/treesitter",
			})
			require("nvim-treesitter").install(languages)

			-- Map filetypes whose name differs from their parser.
			vim.treesitter.language.register("bash", { "sh", "zsh" })
			vim.treesitter.language.register("vimdoc", { "help" })
			vim.treesitter.language.register("git_config", { "gitconfig" })

			vim.api.nvim_create_autocmd("FileType", {
				pattern = filetypes,
				group = vim.api.nvim_create_augroup("TreesitterAttach", { clear = true }),
				callback = function(args)
					-- Highlighting. If the parser is not installed yet this
					-- fails, and we skip folding/indent so they don't error.
					if not pcall(vim.treesitter.start, args.buf) then
						return
					end

					-- Folding (native; nvim-ufo only adds preview on top)
					vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
					vim.wo[0][0].foldmethod = "expr"

					-- Indentation (upstream marks this experimental)
					vim.bo[args.buf].indentexpr = "v:lua.require('nvim-treesitter').indentexpr()"
				end,
			})
		end,
	},

	{
		-- Function/class-aware text objects and jumps. Kept separate from
		-- mini.ai (lua/plugins/editing.lua): mini.ai owns general-purpose
		-- objects; this owns the treesitter-only function/class objects and
		-- the ]f / [f jump motions.
		"nvim-treesitter/nvim-treesitter-textobjects",
		branch = "main",
		event = "VeryLazy",
		dependencies = { "nvim-treesitter/nvim-treesitter" },
		config = function()
			require("nvim-treesitter-textobjects").setup({
				select = { lookahead = true },
				move = { set_jumps = true },
			})

			local select = require("nvim-treesitter-textobjects.select")
			local move = require("nvim-treesitter-textobjects.move")
			local map = vim.keymap.set

			map({ "x", "o" }, "af", function()
				select.select_textobject("@function.outer", "textobjects")
			end, { desc = "Around function" })
			map({ "x", "o" }, "if", function()
				select.select_textobject("@function.inner", "textobjects")
			end, { desc = "Inside function" })
			map({ "x", "o" }, "ac", function()
				select.select_textobject("@class.outer", "textobjects")
			end, { desc = "Around class" })
			map({ "x", "o" }, "ic", function()
				select.select_textobject("@class.inner", "textobjects")
			end, { desc = "Inside class" })
			map({ "x", "o" }, "aa", function()
				select.select_textobject("@parameter.outer", "textobjects")
			end, { desc = "Around argument" })
			map({ "x", "o" }, "ia", function()
				select.select_textobject("@parameter.inner", "textobjects")
			end, { desc = "Inside argument" })

			-- Deliberately NOT ]m/[m or ]c/[c: those are native Vim motions
			-- (method jump and diff-mode change jump) worth keeping,
			-- especially with diffview/neogit. ]f/[f and ]C/[C avoid them.
			map("n", "]f", function()
				move.goto_next_start("@function.outer", "textobjects")
			end, { desc = "Next function start" })
			map("n", "[f", function()
				move.goto_previous_start("@function.outer", "textobjects")
			end, { desc = "Previous function start" })
			map("n", "]C", function()
				move.goto_next_start("@class.outer", "textobjects")
			end, { desc = "Next class start" })
			map("n", "[C", function()
				move.goto_previous_start("@class.outer", "textobjects")
			end, { desc = "Previous class start" })
		end,
	},

	{
		-- Muted, grayscale/blue-grey bracket-depth colors, not a literal
		-- rainbow. Remaps the highlight groups to a 5-step luminance ramp.
		-- Colors are (re)applied by lua/ui/theme-switcher.lua on every
		-- colorscheme change.
		"hiphish/rainbow-delimiters.nvim",
		event = "VeryLazy",
		config = function()
			vim.g.rainbow_delimiters = {
				strategy = { [""] = "rainbow-delimiters.strategy.global" },
				query = { [""] = "rainbow-delimiters", lua = "rainbow-blocks" },
				highlight = {
					"RainbowDelimiterMuted1",
					"RainbowDelimiterMuted2",
					"RainbowDelimiterMuted3",
					"RainbowDelimiterMuted4",
					"RainbowDelimiterMuted5",
				},
			}
		end,
	},

	{
		-- A real preview of what's inside a fold before you open it.
		-- Native folding doesn't provide this on its own.
		"kevinhwang91/nvim-ufo",
		dependencies = "kevinhwang91/promise-async",
		event = "VeryLazy",
		opts = {
			provider_selector = function()
				return { "treesitter", "indent" }
			end,
		},
		keys = {
			{
				"zR",
				function()
					require("ufo").openAllFolds()
				end,
				desc = "Open all folds",
			},
			{
				"zM",
				function()
					require("ufo").closeAllFolds()
				end,
				desc = "Close all folds",
			},
			{
				"zK",
				function()
					require("ufo").peekFoldedLinesUnderCursor()
				end,
				desc = "Peek fold",
			},
		},
	},
}
