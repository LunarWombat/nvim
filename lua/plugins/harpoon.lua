-- ============================================================================
-- plugins/harpoon.lua
-- ============================================================================

return {
  {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
    keys = {
      { "<leader>ha", function() require("harpoon"):list():add() end, desc = "Harpoon: add file" },
      { "<leader>hh", function() require("harpoon").ui:toggle_quick_menu(require("harpoon"):list()) end, desc = "Harpoon: toggle menu" },
      { "<leader>1", function() require("harpoon"):list():select(1) end, desc = "Harpoon: file 1" },
      { "<leader>2", function() require("harpoon"):list():select(2) end, desc = "Harpoon: file 2" },
      { "<leader>3", function() require("harpoon"):list():select(3) end, desc = "Harpoon: file 3" },
      { "<leader>4", function() require("harpoon"):list():select(4) end, desc = "Harpoon: file 4" },
      { "<C-S-p>", function() require("harpoon"):list():prev() end, desc = "Harpoon: previous file" },
      { "<C-S-n>", function() require("harpoon"):list():next() end, desc = "Harpoon: next file" },
    },
    config = function()
      require("harpoon"):setup({
        settings = { save_on_toggle = true },
      })
    end,
  },
}
