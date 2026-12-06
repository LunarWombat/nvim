-- ============================================================================
-- ui/statusline-components.lua
-- Small, reusable lualine component functions. Kept separate from
-- plugins/ui.lua so the plugin spec file stays a readable manifest and the
-- actual logic is unit-testable/greppable on its own.
-- ============================================================================

local M = {}

-- LSP progress spinner, e.g. "rust-analyzer indexing...". Uses
-- vim.ui.progress_status(), added in Neovim 0.12; disappears cleanly on
-- older builds instead of erroring.
function M.lsp_progress()
  if vim.fn.has("nvim-0.12") == 0 then
    return ""
  end
  local ok, status = pcall(vim.ui.progress_status)
  if not ok or not status or status == "" then
    return ""
  end
  return status
end

function M.macro_recording()
  local reg = vim.fn.reg_recording()
  if reg == "" then
    return ""
  end
  return "recording @" .. reg
end

return M
