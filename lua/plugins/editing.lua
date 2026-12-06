-- ============================================================================
-- plugins/editing.lua
--
-- Note what's absent: no commenting plugin (Neovim 0.10+ ships native
-- `gc`/`gcc` via 'commentstring', which is all our target filetypes need --
-- see DOCUMENTATION.md "Editing"), and no dressing.nvim/nui-based input
-- plugin (native vim.ui.input already respects 'winborder', and
-- telescope-ui-select in plugins/telescope.lua covers vim.ui.select).
-- ============================================================================

return {
  {
    -- One repo, three focused modules -- pairs, surround, and enhanced
    -- (treesitter-aware) text objects -- from a single well-maintained
    -- author, instead of three separate plugins with three separate
    -- update cadences.
    "echasnovski/mini.nvim",
    event = "VeryLazy",
    config = function()
      require("mini.pairs").setup()

      require("mini.surround").setup({
        mappings = {
          add = "gsa",
          delete = "gsd",
          find = "gsf",
          find_left = "gsF",
          highlight = "gsh",
          replace = "gsr",
          update_n_lines = "gsn",
        },
      })

      require("mini.ai").setup({ n_lines = 500 })
    end,
  },

  {
    -- Modern replacement for hop.nvim/lightspeed.nvim: label-based jump to
    -- any visible location, plus a treesitter-node select mode.
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {
      modes = { char = { enabled = false } }, -- leave native f/t/;/, completely untouched
    },
    keys = {
      { "s", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "Flash jump" },
      { "S", mode = { "n", "x", "o" }, function() require("flash").treesitter() end, desc = "Flash treesitter select" },
      { "r", mode = "o", function() require("flash").remote() end, desc = "Remote Flash action" },
    },
  },

  {
    -- Project-wide search & replace with a live preview buffer -- the
    -- "better replace" the brief asks for, complementing native :s for
    -- single-buffer substitutions (which already gets a live preview via
    -- 'inccommand=split', see core/options.lua).
    "MagicDuck/grug-far.nvim",
    cmd = "GrugFar",
    keys = {
      { "<leader>sr", function() require("grug-far").open() end, desc = "Search & replace (project)" },
      { "<leader>sw", function() require("grug-far").open({ prefills = { search = vim.fn.expand("<cword>") } }) end, desc = "Search & replace word under cursor" },
    },
    opts = { headerMaxWidth = 80 },
  },
}
