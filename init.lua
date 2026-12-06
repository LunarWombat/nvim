-- ============================================================================
-- init.lua
--
-- Entry point only. Keep this file thin -- it just sequences load order.
-- All actual configuration lives under lua/. See DOCUMENTATION.md for the
-- architecture and the reasoning behind every major decision.
-- ============================================================================

-- 1. Fundamental options (leader key, UI, editing behaviour). Must run
--    before lazy.nvim / colorschemes load.
require("core.options")

-- 2. Bootstrap lazy.nvim and load every spec under lua/plugins/.
require("config.lazy")

-- 3. Keymaps not owned by a specific plugin.
require("core.keymaps")

-- 4. Autocommands.
require("core.autocmds")

-- 5. Apply the persisted (or default) colorscheme, with the transparency /
--    muted-rainbow overrides layered on top.
require("ui.theme-switcher").setup()

local templates = require("file_templates")

vim.api.nvim_create_autocmd("VimEnter", {
	callback = function()
		vim.o.showtabline = 0
	end,
})

vim.api.nvim_create_user_command("Cpp", function(opts)
	if opts.args ~= "" then
		templates.cpp(opts.args)
	else
		templates.cpp()
	end
end, { nargs = "?" })

vim.api.nvim_create_user_command("Hpp", function(opts)
	if opts.args ~= "" then
		templates.hpp(opts.args)
	else
		templates.hpp()
	end
end, { nargs = "?" })

vim.api.nvim_create_user_command("MainCpp", function()
	templates.main()
end, {})

vim.api.nvim_create_user_command("Class", function(opts)
	if opts.args ~= "" then
		templates.class(opts.args)
	else
		templates.class()
	end
end, { nargs = "?" })
