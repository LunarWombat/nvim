-- ============================================================================
-- lsp/init.lua
--
-- Everything that makes the LSP stack in plugins/lsp.lua actually behave
-- the way DOCUMENTATION.md describes: diagnostic look-and-feel, Mason
-- install lists, capability injection from blink.cmp, per-server config
-- application, and buffer-local keymaps on attach.
-- ============================================================================

local M = {}

function M.setup()
	vim.lsp.inlay_hint.enable(false)
	M.setup_diagnostics()
	M.setup_mason()
	M.setup_capabilities()
	M.apply_server_configs()
	M.setup_attach()
end

function M.setup_diagnostics()
	local sev = vim.diagnostic.severity
	local default_virtual_text = { spacing = 2, source = "if_many", prefix = "■" }

	vim.diagnostic.config({
		severity_sort = true,
		underline = true,
		update_in_insert = false,
		virtual_text = default_virtual_text,
		virtual_lines = false, -- off by default (noisy in dense code); toggle with <leader>cl
		signs = {
			text = {
				[sev.ERROR] = "E",
				[sev.WARN] = "W",
				[sev.INFO] = "I",
				[sev.HINT] = "H",
			},
		},
		float = { border = "rounded", source = true },
	})

	vim.keymap.set("n", "<leader>cl", function()
		if vim.diagnostic.config().virtual_lines then
			vim.diagnostic.config({ virtual_lines = false, virtual_text = default_virtual_text })
		else
			vim.diagnostic.config({ virtual_lines = true, virtual_text = false })
		end
	end, { desc = "Toggle diagnostic virtual lines" })
end

function M.setup_mason()
	require("mason").setup({ ui = { border = "rounded" } })

	require("mason-lspconfig").setup({
		ensure_installed = require("lsp.servers").ensure_installed(),
		automatic_enable = true,
	})

	require("mason-tool-installer").setup({
		ensure_installed = require("lsp.servers").tools(),
		auto_update = false,
		run_on_start = true,
	})
end

function M.setup_capabilities()
	-- Applied to every server via the '*' wildcard config, so blink.cmp's
	-- extended capabilities (snippet support, resolve, etc.) reach every
	-- language server uniformly. Per-server files can still layer their own
	-- capabilities on top if a specific server ever needs it.
	vim.lsp.config("*", {
		capabilities = require("blink.cmp").get_lsp_capabilities(),
	})
end

function M.apply_server_configs()
	for name, config in pairs(require("lsp.servers").configs()) do
		vim.lsp.config(name, config)
	end
end

function M.setup_attach()
	vim.api.nvim_create_autocmd("LspAttach", {
		group = vim.api.nvim_create_augroup("LspAttach", { clear = true }),
		callback = function(args)
			local buf = args.buf
			local client = vim.lsp.get_client_by_id(args.data.client_id)
			if not client then
				return
			end

			local function map(mode, lhs, rhs, desc)
				vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc })
			end

			-- Neovim >=0.11 ships its own LSP mnemonic defaults on attach --
			-- grn (rename), gra (code action), grr (references), gri
			-- (implementation), gO (document symbols) -- which this config
			-- deliberately leaves alone. Only two things are added: `gd` (Neovim
			-- does not claim it by default, to avoid overriding the vim-native
			-- motion of the same name) and insert-mode signature help.
			map("n", "gd", vim.lsp.buf.definition, "Goto definition")
			map("n", "gD", vim.lsp.buf.declaration, "Goto declaration")
			map("i", "<C-s>", vim.lsp.buf.signature_help, "Signature help")

			map("n", "<leader>ch", function()
				local enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = buf })
				vim.lsp.inlay_hint.enable(not enabled, { bufnr = buf })
			end, "Toggle inlay hints")

			-- Winbar breadcrumbs (module > impl > fn), only for clients that can
			-- actually supply a symbol outline.
			if client:supports_method("textDocument/documentSymbol") then
				local ok_navic, navic = pcall(require, "nvim-navic")
				if ok_navic then
					navic.attach(client, buf)
					vim.wo.winbar = "%{%v:lua.require('nvim-navic').get_location()%}"
				end
			end
		end,
	})
end

return M
