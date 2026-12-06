-- ============================================================================
-- lsp/servers/init.lua
--
-- Central registry. Every entry here gets (1) auto-installed via Mason,
-- (2) auto-enabled via vim.lsp.enable (through mason-lspconfig), and
-- (3) its vim.lsp.config() override applied by lua/lsp/init.lua.
--
-- To add a language: drop a new file in lsp/servers/<name>.lua that
-- returns a plain vim.lsp.config()-shaped table (settings/cmd/filetypes/...,
-- or {} to just use nvim-lspconfig's shipped default), then add its name
-- to the `servers` list below.
-- ============================================================================

local servers = {
  "rust_analyzer",
  "lua_ls",
  "clangd",
  "zls",
  "taplo",
  "marksman",
  "jsonls",
  "yamlls",
  "bashls",
}

local M = {}

function M.ensure_installed()
  return servers
end

function M.configs()
  local out = {}
  for _, server in ipairs(servers) do
    local ok, def = pcall(require, "lsp.servers." .. server)
    out[server] = ok and def or {}
  end
  return out
end

-- Formatters/linters that are not LSP servers, installed via
-- mason-tool-installer rather than mason-lspconfig. rustfmt is
-- deliberately absent: it ships with the Rust toolchain via `rustup
-- component add rustfmt` rather than through Mason -- see README.md.
function M.tools()
  return {
    "stylua",
    "shfmt",
    "shellcheck",
    "clang-format",
    "jq",
    "yamlfmt",
  }
end

return M
