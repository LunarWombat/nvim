-- ============================================================================
-- core/autocmds.lua
-- ============================================================================

local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd

-- Briefly highlight yanked text.
autocmd("TextYankPost", {
	group = augroup("HighlightYank", { clear = true }),
	callback = function()
		vim.hl.on_yank({ higroup = "IncSearch", timeout = 150 })
	end,
})

-- Restore cursor to the last known position when reopening a file.
autocmd("BufReadPost", {
	group = augroup("RestoreCursor", { clear = true }),
	callback = function(args)
		local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
		local line_count = vim.api.nvim_buf_line_count(args.buf)
		if mark[1] > 0 and mark[1] <= line_count then
			vim.cmd('normal! g`"zz')
		end
	end,
})

-- Trim trailing whitespace on save, preserving the cursor/view.
autocmd("BufWritePre", {
	group = augroup("TrimWhitespace", { clear = true }),
	pattern = "*",
	callback = function()
		local view = vim.fn.winsaveview()
		vim.cmd([[keeppatterns %s/\s\+$//e]])
		vim.fn.winrestview(view)
	end,
})

-- Auto-create missing parent directories on save.
autocmd("BufWritePre", {
	group = augroup("AutoCreateDir", { clear = true }),
	callback = function(args)
		if args.match:match("^%a+://") then
			return -- skip non-file buffers (e.g. oil://, fugitive://)
		end
		local file = vim.uv.fs_realpath(args.match) or args.match
		vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
	end,
})

-- Close certain filetypes with a single 'q'.
autocmd("FileType", {
	group = augroup("CloseWithQ", { clear = true }),
	pattern = { "qf", "help", "man", "lspinfo", "checkhealth", "notify" },
	callback = function(event)
		vim.bo[event.buf].buflisted = false
		vim.keymap.set("n", "q", "<cmd>close<CR>", { buffer = event.buf, silent = true })
	end,
})

-- Bare safety net for very large files, independent of snacks.bigfile (see
-- lua/plugins/ui.lua) in case that plugin is ever removed.
autocmd("BufReadPre", {
	group = augroup("LargeFileSafety", { clear = true }),
	callback = function(args)
		local ok, stats = pcall(vim.uv.fs_stat, args.match)
		if ok and stats and stats.size > 2 * 1024 * 1024 then
			vim.b[args.buf].large_buf = true
			vim.opt_local.foldmethod = "manual"
			vim.opt_local.spell = false
		end
	end,
})

-- Format-on-save escape hatch: `:FormatDisable` / `:FormatDisable!` (buffer
-- vs global) and `:FormatEnable`, consumed by conform.nvim's
-- format_on_save (see lua/plugins/formatting.lua).
vim.api.nvim_create_user_command("FormatDisable", function(bang_args)
	if bang_args.bang then
		vim.g.disable_autoformat = true
	else
		vim.b.disable_autoformat = true
	end
end, { bang = true, desc = "Disable autoformat-on-save (add ! for globally)" })

vim.api.nvim_create_user_command("FormatEnable", function()
	vim.b.disable_autoformat = false
	vim.g.disable_autoformat = false
end, { desc = "Re-enable autoformat-on-save" })

vim.api.nvim_create_autocmd("BufWritePre", {
	pattern = { "*.cpp", "*.hpp", "*.c", "*.h" },
	callback = function()
		local view = vim.fn.winsaveview()

		vim.lsp.buf.format({ async = false })

		vim.fn.winrestview(view)

		--vim.cmd("silent! %!clang-format")
	end,
})

local M = {}

local function write_file(path, lines)
	local file = io.open(path, "w")
	if not file then
		vim.notify("Could not create " .. path, vim.log.levels.ERROR)
		return
	end
	file:write(table.concat(lines, "\n"))
	file:write("\n")
	file:close()
end
