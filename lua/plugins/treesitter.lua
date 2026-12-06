-- ============================================================================
-- plugins/treesitter.lua
-- ============================================================================

-- Filetypes treesitter is switched on for. Kept as a local so both the
-- installer call and the FileType autocommand below stay in sync.
local languages = {
  "rust", "lua", "luadoc", "c", "cpp", "zig", "toml", "markdown",
  "markdown_inline", "json", "jsonc", "yaml", "bash",
  -- small, load-bearing extras: these make treesitter's own highlighting
  -- and Neovim's help/config files first-class too.
  "query", "vim", "vimdoc", "regex", "diff", "gitcommit", "git_config",
}

return {
  {
    -- Actively-maintained continuation of nvim-treesitter's `main` rewrite.
    -- The original nvim-treesitter/nvim-treesitter repo was archived
    -- (read-only, no further commits) in April 2026. This fork keeps the
    -- exact same rewritten API but sources parsers/queries from a
    -- distributed community registry instead of a now-frozen snapshot, so
    -- language support keeps getting updates. Functionally a drop-in
    -- replacement -- only the git remote changed.
    "neovim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",
    lazy = false,
    dependencies = {
      -- The distributed community registry this fork reads parser/query
      -- locations from. Required as of the current `main` branch -- without
      -- it you'll get "Missing required dependency" on startup.
      "neovim-treesitter/treesitter-parser-registry",
    },
    config = function()
      require("nvim-treesitter").setup({
        install_dir = vim.fn.stdpath("data") .. "/treesitter",
      })
      require("nvim-treesitter").install(languages)

      vim.api.nvim_create_autocmd("FileType", {
        pattern = languages,
        group = vim.api.nvim_create_augroup("TreesitterAttach", { clear = true }),
        callback = function(args)
          -- Highlighting
          pcall(vim.treesitter.start, args.buf)

          -- Folding (native -- nvim-ufo below only adds a nicer
          -- preview/foldtext on top of this, it isn't required for folding
          -- to work at all)
          vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
          vim.wo[0][0].foldmethod = "expr"

          -- Indentation (upstream marks this "experimental", but it's a
          -- meaningful improvement over smartindent for Rust/C++/Zig's
          -- brace and match-arm styles)
          vim.bo[args.buf].indentexpr = "v:lua.require('nvim-treesitter').indentexpr()"
        end,
      })
    end,
  },

  {
    -- Function/class-aware text objects and jumps. Kept separate from
    -- mini.ai (lua/plugins/editing.lua): mini.ai owns general-purpose
    -- objects (quotes, brackets, arguments, custom user objects); this owns
    -- the treesitter-only "select a function/class" objects and the
    -- "]m / [m jump to next/previous function" motions mini.ai doesn't do.
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    event = "VeryLazy",
    dependencies = { "neovim-treesitter/nvim-treesitter" },
    config = function()
      require("nvim-treesitter-textobjects").setup({
        select = { lookahead = true },
        move = { set_jumps = true },
      })

      local select = require("nvim-treesitter-textobjects.select")
      local move = require("nvim-treesitter-textobjects.move")
      local map = vim.keymap.set

      map({ "x", "o" }, "af", function() select.select_textobject("@function.outer", "textobjects") end, { desc = "Around function" })
      map({ "x", "o" }, "if", function() select.select_textobject("@function.inner", "textobjects") end, { desc = "Inside function" })
      map({ "x", "o" }, "ac", function() select.select_textobject("@class.outer", "textobjects") end, { desc = "Around class" })
      map({ "x", "o" }, "ic", function() select.select_textobject("@class.inner", "textobjects") end, { desc = "Inside class" })
      map({ "x", "o" }, "aa", function() select.select_textobject("@parameter.outer", "textobjects") end, { desc = "Around argument" })
      map({ "x", "o" }, "ia", function() select.select_textobject("@parameter.inner", "textobjects") end, { desc = "Inside argument" })

      -- Deliberately NOT ]m/[m or ]c/[c: those are native Vim motions
      -- (method-jump heuristic and diff-mode next/previous change,
      -- respectively) that this config wants to keep working, especially
      -- with diffview/neogit in the mix. ]f/[f and ]C/[C give the same
      -- treesitter-powered jump without shadowing either one.
      map("n", "]f", function() move.goto_next_start("@function.outer", "textobjects") end, { desc = "Next function start" })
      map("n", "[f", function() move.goto_previous_start("@function.outer", "textobjects") end, { desc = "Previous function start" })
      map("n", "]C", function() move.goto_next_start("@class.outer", "textobjects") end, { desc = "Next class start" })
      map("n", "[C", function() move.goto_previous_start("@class.outer", "textobjects") end, { desc = "Previous class start" })
    end,
  },

  {
    -- Muted, grayscale/blue-grey bracket-depth colors -- deliberately NOT a
    -- literal rainbow. Real rainbow hues would break the monotone brief,
    -- but Rust/C++ generic and template nesting genuinely gets hard to
    -- parse without *some* depth cue. This remaps the highlight groups to a
    -- 5-step luminance ramp instead of hue. Colors are (re)applied by
    -- lua/ui/theme-switcher.lua every time the colorscheme changes.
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
    -- The one treesitter add-on in this config that's a pure nice-to-have
    -- rather than a native-API wrapper: a real preview of what's inside a
    -- fold before you open it. Folding a 300-line `impl` block or `match`
    -- and seeing its actual contents in a floating preview is a genuine
    -- time-saver that native folding doesn't provide on its own.
    "kevinhwang91/nvim-ufo",
    dependencies = "kevinhwang91/promise-async",
    event = "VeryLazy",
    opts = {
      provider_selector = function()
        return { "treesitter", "indent" }
      end,
    },
    keys = {
      { "zR", function() require("ufo").openAllFolds() end, desc = "Open all folds" },
      { "zM", function() require("ufo").closeAllFolds() end, desc = "Close all folds" },
      { "zK", function() require("ufo").peekFoldedLinesUnderCursor() end, desc = "Peek fold" },
    },
  },
}
