-- ============================================================================
-- core/incremental-selection.lua
--
-- nvim-treesitter's rewritten `main` branch intentionally dropped the old
-- "incremental_selection" module -- upstream's own rationale for the 1.0
-- rewrite called it a proof-of-concept rather than a real feature, and
-- suggested reimplementing it directly on `vim.treesitter` if you still
-- want it. That's exactly what this file does: expand the selection to the
-- enclosing treesitter node, and shrink back down again, with zero
-- dependencies and nothing to ever update.
--
-- Bound to <CR> (expand) / <BS> (shrink) in core/keymaps.lua.
-- ============================================================================

local M = {}

-- Stack of previous selections for this buffer, so "shrink" is an exact
-- pop rather than a recomputation from scratch.
local selection_stack = {}

local function get_visual_range()
	local s = vim.fn.getpos("v")
	local e = vim.fn.getpos(".")
	local srow, scol = s[2] - 1, s[3] - 1
	local erow, ecol = e[2] - 1, e[3]
	if srow > erow or (srow == erow and scol > ecol) then
		srow, erow = erow, srow
		scol, ecol = ecol, scol
	end
	return srow, scol, erow, ecol
end

local function set_visual_selection(srow, scol, erow, ecol)
	vim.api.nvim_win_set_cursor(0, { srow + 1, scol })
	vim.cmd("normal! v")
	vim.api.nvim_win_set_cursor(0, { erow + 1, math.max(ecol - 1, 0) })
end

local function init_selection()
	local ok = pcall(vim.treesitter.get_parser, 0)
	if not ok then
		return
	end

	selection_stack = {}
	local row, col = unpack(vim.api.nvim_win_get_cursor(0))
	local node = vim.treesitter.get_node({ pos = { row - 1, col } })
	if not node then
		return
	end

	local srow, scol, erow, ecol = node:range()
	table.insert(selection_stack, { srow, scol, erow, ecol })
	set_visual_selection(srow, scol, erow, ecol)
end

local function grow_selection()
	local srow, scol, erow, ecol = get_visual_range()
	local node = vim.treesitter.get_node({ pos = { srow, scol } })
	if not node then
		return
	end

	-- Walk up the tree until we find an ancestor strictly larger than the
	-- current selection, so repeated presses always make visible progress.
	while node do
		local nsrow, nscol, nerow, necol = node:range()
		local grows = nsrow < srow
			or nerow > erow
			or (nsrow == srow and nscol < scol)
			or (nerow == erow and necol > ecol)
		if grows then
			table.insert(selection_stack, { nsrow, nscol, nerow, necol })
			set_visual_selection(nsrow, nscol, nerow, necol)
			return
		end
		node = node:parent()
	end
end

function M.expand()
	local mode = vim.fn.mode()
	if mode == "v" or mode == "V" or mode == "\22" then
		grow_selection()
	else
		init_selection()
	end
end

function M.shrink()
	if #selection_stack <= 1 then
		return
	end
	table.remove(selection_stack)
	local prev = selection_stack[#selection_stack]
	set_visual_selection(prev[1], prev[2], prev[3], prev[4])
end

return M
