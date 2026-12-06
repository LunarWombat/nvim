-- ============================================================================
-- core/keymaps.lua
--
-- Keymaps that are NOT owned by a specific plugin live here. Plugin-specific
-- keymaps live next to their plugin spec (lua/plugins/*.lua) via lazy.nvim's
-- `keys` table, so a plugin is never loaded just to read its own keymap.
--
-- See KEYMAPS.md for the full, categorized reference of every mapping in
-- this config (this file and every plugins/*.lua file combined).
-- ============================================================================

local map = vim.keymap.set

local function desc(d)
	return { desc = d, silent = true }
end

-- ---------------------------------------------------------------------------
-- General
-- ---------------------------------------------------------------------------
map("i", "jk", "<Esc>", desc("Exit insert mode"))
map("n", "<Esc>", "<cmd>nohlsearch<CR>", desc("Clear search highlight"))
map("n", "<leader>w", "<cmd>w<CR>", desc("Save file"))
map("n", "<leader>q", "<cmd>q<CR>", desc("Quit window"))
map("n", "<leader>Q", "<cmd>qa<CR>", desc("Quit all"))

-- ---------------------------------------------------------------------------
-- Window navigation / management
-- ---------------------------------------------------------------------------
map("n", "<C-h>", "<C-w>h", desc("Focus window left"))
map("n", "<C-j>", "<C-w>j", desc("Focus window below"))
map("n", "<C-k>", "<C-w>k", desc("Focus window above"))
map("n", "<C-l>", "<C-w>l", desc("Focus window right"))

map("n", "<leader>sv", "<C-w>v", desc("Split window vertically"))
map("n", "<leader>sh", "<C-w>s", desc("Split window horizontally"))
map("n", "<leader>se", "<C-w>=", desc("Equalize window sizes"))
map("n", "<leader>sx", "<cmd>close<CR>", desc("Close split"))

map("n", "<C-Up>", "<cmd>resize +2<CR>", desc("Increase window height"))
map("n", "<C-Down>", "<cmd>resize -2<CR>", desc("Decrease window height"))
map("n", "<C-Left>", "<cmd>vertical resize -2<CR>", desc("Decrease window width"))
map("n", "<C-Right>", "<cmd>vertical resize +2<CR>", desc("Increase window width"))

-- ---------------------------------------------------------------------------
-- Buffers
-- ---------------------------------------------------------------------------
map("n", "<S-h>", "<cmd>bprevious<CR>", desc("Previous buffer"))
map("n", "<S-l>", "<cmd>bnext<CR>", desc("Next buffer"))
map("n", "<leader>bd", "<cmd>bdelete<CR>", desc("Delete buffer"))

-- ---------------------------------------------------------------------------
-- Better line movement / indenting / joining
-- ---------------------------------------------------------------------------
map("v", "J", ":m '>+1<CR>gv=gv", desc("Move selection down"))
map("v", "K", ":m '<-2<CR>gv=gv", desc("Move selection up"))
map("v", "<", "<gv", desc("Indent left, keep selection"))
map("v", ">", ">gv", desc("Indent right, keep selection"))
map("n", "J", "mzJ`z", desc("Join line below, keep cursor position"))

-- ---------------------------------------------------------------------------
-- Scrolling / search that keeps the cursor centered
-- ---------------------------------------------------------------------------
map("n", "<C-d>", "<C-d>zz", desc("Half-page down, centered"))
map("n", "<C-u>", "<C-u>zz", desc("Half-page up, centered"))
map("n", "n", "nzzzv", desc("Next search result, centered"))
map("n", "N", "Nzzzv", desc("Previous search result, centered"))

-- ---------------------------------------------------------------------------
-- Clipboard-safe paste / delete / yank
-- ---------------------------------------------------------------------------
map("x", "<leader>p", [["_dP]], desc("Paste, keep yanked text in register"))
map({ "n", "v" }, "<leader>d", [["_d]], desc("Delete without yanking"))
map({ "n", "v" }, "<leader>y", [["+y]], desc("Yank to system clipboard"))
map("n", "<leader>Y", [["+Y]], desc("Yank line to system clipboard"))

-- ---------------------------------------------------------------------------
-- Quickfix list
-- ---------------------------------------------------------------------------
map("n", "]q", "<cmd>cnext<CR>zz", desc("Next quickfix item"))
map("n", "[q", "<cmd>cprev<CR>zz", desc("Previous quickfix item"))

-- ---------------------------------------------------------------------------
-- Diagnostics (native vim.diagnostic API; Trouble adds the panel on top --
-- see lua/plugins/diagnostics.lua)
-- ---------------------------------------------------------------------------
map("n", "[d", function()
	vim.diagnostic.jump({ count = -1, float = true })
end, desc("Previous diagnostic"))
map("n", "]d", function()
	vim.diagnostic.jump({ count = 1, float = true })
end, desc("Next diagnostic"))
map("n", "<leader>cd", vim.diagnostic.open_float, desc("Line diagnostics float"))

-- ---------------------------------------------------------------------------
-- Terminal mode
-- ---------------------------------------------------------------------------
map("t", "<Esc><Esc>", "<C-\\><C-n>", desc("Exit terminal mode"))

-- ---------------------------------------------------------------------------
-- Incremental selection (treesitter-based). Implemented natively in
-- core/incremental-selection.lua -- see that file for why this is hand
-- rolled rather than a plugin dependency.
-- ---------------------------------------------------------------------------
local incsel = require("core.incremental-selection")
map({ "n", "x" }, "<CR>", incsel.expand, desc("Expand selection to enclosing treesitter node"))
map("x", "<BS>", incsel.shrink, desc("Shrink selection to previous treesitter node"))

-- ---------------------------------------------------------------------------
-- Config maintenance
-- ---------------------------------------------------------------------------
map("n", "<leader>L", "<cmd>Lazy<CR>", desc("Open Lazy plugin manager"))
map("n", "<leader>M", "<cmd>Mason<CR>", desc("Open Mason installer"))

map("n", "<leader>T", "<cmd>ThemePick<CR>", desc("Change Theme"))

vim.api.nvim_create_user_command("InlayToggle", function()
	vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end, {})

vim.keymap.set("n", "<leader>ih", "<cmd>InlayToggle<CR>", { desc = "Toggle inlay hints" })

-- ---------------------------------------------------------------------------
-- Buffer menu (<leader>E). MRU-ordered floating picker: sorted by most
-- recently *entered* buffer, with file-type icons, current-buffer / modified
-- markers, and in-menu actions (split, vsplit, tab, delete). Falls back
-- gracefully if nvim-web-devicons isn't loaded.
-- ---------------------------------------------------------------------------

-- MRU tracking: getbufinfo().lastused only has second resolution, so buffers
-- entered within the same second would tie; stamp a strictly increasing
-- counter on each BufEnter instead.
local mru_seq = 0
vim.api.nvim_create_autocmd("BufEnter", {
	callback = function(args)
		mru_seq = mru_seq + 1
		vim.b[args.buf].__mru_seq = mru_seq
	end,
})

local function buffer_menu()
	local devicons_ok, devicons = pcall(require, "nvim-web-devicons")

	local function icon_for(bufnr, display)
		if not devicons_ok then
			return " ", "Normal"
		end
		local name = vim.api.nvim_buf_get_name(bufnr)
		local icon, hl = devicons.get_icon(
			name ~= "" and name or display,
			name ~= "" and vim.fn.fnamemodify(name, ":e") or nil,
			{ default = true }
		)
		return icon or " ", hl or "Normal"
	end

	-- Last two path segments, for when several buffers share a basename.
	local function compact_path(path)
		local segs = {}
		for s in path:gmatch("[^/\\]+") do
			table.insert(segs, s)
		end
		if #segs <= 2 then
			return path
		end
		return "..../" .. segs[#segs - 1] .. "/" .. segs[#segs]
	end

	local bufs = vim.fn.getbufinfo({ buflisted = 1 })
	table.sort(bufs, function(a, b)
		local sa = vim.b[a.bufnr].__mru_seq or 0
		local sb = vim.b[b.bufnr].__mru_seq or 0
		if sa ~= sb then
			return sa > sb
		end
		return a.bufnr > b.bufnr
	end)

	local cur = vim.api.nvim_get_current_buf()
	local rows, ids = {}, {}
	local basenames, max_nr = {}, 0
	for _, info in ipairs(bufs) do
		max_nr = math.max(max_nr, info.bufnr)
		local name = vim.api.nvim_buf_get_name(info.bufnr)
		local base = name ~= "" and vim.fn.fnamemodify(name, ":t") or nil
		basenames[base] = (basenames[base] or 0) + 1
		rows[#rows + 1] = {
			bufnr = info.bufnr,
			base = base,
			name = name,
		}
		ids[#ids + 1] = info.bufnr
	end

	if #rows == 0 then
		vim.notify("No listed buffers", vim.log.levels.INFO)
		return
	end

	local lines = {}
	for i, row in ipairs(rows) do
		local display = row.base
		if not display then
			local bt = vim.bo[row.bufnr].buftype
			display = bt ~= "" and ("[" .. bt .. "]") or "[No Name]"
		elseif basenames[display] > 1 then
			-- Disambiguate colliding basenames with a tail path.
			display = compact_path(vim.fn.fnamemodify(row.name, ":~:."))
		end

		local icon, hl = icon_for(row.bufnr, display)
		local prefix = row.bufnr == cur and "▶ " or "  "
		local suffix = vim.bo[row.bufnr].modified and " ●" or ""
		local line = prefix .. icon .. " " .. display .. suffix

		lines[i] = {
			row = i - 1,
			text = line,
			bufnr = row.bufnr,
			icon_hl = hl,
			icon_end = #icon,
		}
	end

	local maxlen = 0
	for _, r in ipairs(lines) do
		maxlen = math.max(maxlen, vim.fn.strdisplaywidth(r.text))
	end
	local nr_width = #tostring(max_nr)

	local menu_buf = vim.api.nvim_create_buf(false, true)
	vim.bo[menu_buf].bufhidden = "wipe"
	vim.api.nvim_buf_set_lines(menu_buf, 0, -1, false, vim.tbl_map(function(r)
		-- Pad name column so the bufnr column aligns; bufnr lets you e.g. `:b12`.
		r.nr_col = #r.text + (maxlen - vim.fn.strdisplaywidth(r.text)) + 2
		return r.text .. string.rep(" ", maxlen - vim.fn.strdisplaywidth(r.text)) .. "  " .. r.bufnr
	end, lines))
	vim.bo[menu_buf].modifiable = false

	for _, r in ipairs(lines) do
		-- Current-buffer row tint first, so the icon highlight sits on top.
		if r.bufnr == cur then
			vim.api.nvim_buf_add_highlight(menu_buf, -1, "CursorLine", r.row, 0, -1)
		end
		vim.api.nvim_buf_add_highlight(menu_buf, -1, r.icon_hl, r.row, 0, r.icon_end)
		vim.api.nvim_buf_add_highlight(menu_buf, -1, "Comment", r.row, r.nr_col, r.nr_col + nr_width)
	end

	local height = math.min(#lines, 15)
	local width = math.min(
		maxlen + nr_width + 4,
		math.floor(vim.o.columns * 0.6)
	)
	local win = vim.api.nvim_open_win(menu_buf, true, {
		relative = "editor",
		width = width,
		height = height,
		row = math.floor((vim.o.lines - height) / 2),
		col = math.floor((vim.o.columns - width) / 2),
		style = "minimal",
		border = "rounded",
		title = string.format(" Buffers (%d) ", #lines),
	})
	vim.wo[win].cursorline = true
	vim.wo[win].wrap = false
	vim.wo[win].winhighlight = "Normal:NormalFloat,FloatBorder:FloatBorder,FloatTitle:FloatTitle"

	local function under_cursor()
		return ids[vim.api.nvim_win_get_cursor(win)[1]]
	end

	local function close()
		vim.api.nvim_win_close(win, true)
	end

	local function open(bufnr, how)
		close()
		if how == "split" then
			vim.cmd("split")
		elseif how == "vsplit" then
			vim.cmd("vsplit")
		elseif how == "tab" then
			vim.cmd("tab sb " .. bufnr)
			return
		end
		vim.api.nvim_set_current_buf(bufnr)
	end

	local function select(how)
		open(under_cursor(), how)
	end

	local function delete()
		local bufnr = under_cursor()
		local ok = pcall(vim.api.nvim_buf_delete, bufnr, { force = false })
		if not ok then
			vim.notify("Buffer " .. bufnr .. " has unsaved changes", vim.log.levels.WARN)
			return
		end
		close()
		-- Reopen a fresh menu if buffers remain.
		if #vim.fn.getbufinfo({ buflisted = 1 }) > 0 then
			vim.defer_fn(buffer_menu, 10)
		end
	end

	local function quit()
		close()
	end

	for _, km in ipairs({
		{ "<CR>", select, "Open buffer" },
		{ "s", function()
			select("split")
		end, "Open in split" },
		{ "v", function()
			select("vsplit")
		end, "Open in vsplit" },
		{ "t", function()
			select("tab")
		end, "Open in tab" },
		{ "d", delete, "Delete buffer" },
		{ "q", quit, "Close menu" },
		{ "<Esc>", quit, "Close menu" },
	}) do
		vim.keymap.set("n", km[1], km[2], { buffer = menu_buf, nowait = true })
	end
end

vim.keymap.set("n", "<leader>E", buffer_menu, { desc = "Buffer menu (MRU)" })

local function find_run_script()
	local dir = vim.fn.expand("%:p:h")
	if dir == "" then
		dir = vim.fn.getcwd()
	end
	while dir ~= "/" do
		local candidate = dir .. "/run.sh"
		if vim.fn.filereadable(candidate) == 1 then
			return dir, candidate
		end
		dir = vim.fn.fnamemodify(dir, ":h")
	end
	return nil, nil
end

local function run_build(mode)
	local root, script = find_run_script()
	if not script then
		vim.notify("run.sh not found in any parent directory", vim.log.levels.ERROR)
		return
	end

	local width = math.floor(vim.o.columns * 0.8)
	local height = math.floor(vim.o.lines * 0.8)
	local buf = vim.api.nvim_create_buf(false, true)
	vim.api.nvim_open_win(buf, true, {
		relative = "editor",
		width = width,
		height = height,
		row = math.floor((vim.o.lines - height) / 2),
		col = math.floor((vim.o.columns - width) / 2),
		border = "rounded",
	})

	vim.fn.termopen("time " .. "cd " .. root .. " && ./run.sh " .. "run " .. "--config " .. mode, {
		on_exit = function(_, code)
			local msg = code == 0 and "Build + run finished" or ("Build failed (exit " .. code .. ")")
			vim.notify(msg, code == 0 and vim.log.levels.INFO or vim.log.levels.ERROR)
		end,
	})
	vim.cmd("startinsert")
end

vim.keymap.set("n", "<leader>rb", function()
	run_build("debug")
end, { desc = "Build & run (debug)" })
vim.keymap.set("n", "<leader>rr", function()
	run_build("release")
end, { desc = "Build & run (release)" })

local builtin = require("telescope.builtin")
vim.keymap.set("n", "<leader>p", function()
	builtin.grep_string({ search = vim.fn.input("Find in project: ") })
end)

vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")

vim.keymap.set("n", "<leader>su", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]])
