# Keymaps

Leader is `<Space>`. Every `<leader>` group below shows up as a labeled
popup via which-key the moment you pause mid-chord -- this list is for
reference and for grepping, not for memorizing up front.

Native Vim defaults (motions, operators, `dd`/`yy`/`ciw`/etc.) are assumed
and not re-listed here except where this config changes or deliberately
avoids touching one -- see the "Native motions" note at the end.

## General

| Key | Mode | Action |
|---|---|---|
| `jk` | insert | Exit insert mode |
| `<Esc>` | normal | Clear search highlight |
| `<leader>w` | normal | Save file |
| `<leader>q` | normal | Quit window |
| `<leader>Q` | normal | Quit all |
| `<leader>L` | normal | Open Lazy (plugin manager) |
| `<leader>M` | normal | Open Mason (LSP/tool installer) |

## Windows

| Key | Action |
|---|---|
| `<C-h/j/k/l>` | Focus window left/below/above/right |
| `<leader>sv` / `<leader>sh` | Split vertically / horizontally |
| `<leader>se` | Equalize window sizes |
| `<leader>sx` | Close split |
| `<C-Up/Down/Left/Right>` | Resize window |

## Buffers

| Key | Action |
|---|---|
| `<S-h>` / `<S-l>` | Previous / next buffer |
| `<Tab>` / `<S-Tab>` | Next / previous buffer (bufferline cycle) |
| `<leader>E` | Buffer menu — MRU picker with icons (`<CR>` open, `s`/`v` open in split/vsplit, `t` open in tab, `d` delete, `q`/`<Esc>` close) |
| `<leader>bd` | Delete buffer |
| `<leader>bp` | Pin buffer (bufferline) |
| `<leader>bo` | Close other buffers |

## Editing

| Key | Mode | Action |
|---|---|---|
| `J` / `K` | visual | Move selection down / up |
| `<` / `>` | visual | Indent, keeping selection |
| `J` | normal | Join line below, cursor stays put |
| `<leader>p` | visual (x) | Paste, keep the yanked text in the register |
| `<leader>d` | normal/visual | Delete without yanking |
| `<leader>y` / `<leader>Y` | normal/visual | Yank (line) to system clipboard |
| `<CR>` | normal/visual | Expand selection to enclosing treesitter node |
| `<BS>` | visual | Shrink selection back down |
| `gsa` / `gsd` / `gsr` | normal/visual | mini.surround: add / delete / replace |
| `s` | normal/visual/o-pending | Flash jump (label-based) |
| `S` | normal/visual/o-pending | Flash treesitter-node select |
| `r` | operator-pending | Flash remote action (e.g. `dr` + label = delete at a distance) |
| `gc` / `gcc` | normal/visual | Native comment toggle (linewise / current line) |

## Text objects

| Object | Meaning |
|---|---|
| `af` / `if` | Around / inside function (treesitter) |
| `ac` / `ic` | Around / inside class (treesitter) |
| `aa` / `ia` | Around / inside argument (treesitter) |
| `]f` / `[f` | Next / previous function start |
| `]C` / `[C` | Next / previous class start |

`mini.ai` additionally extends the usual `i`/`a` + bracket/quote objects
(e.g. `ci"`, `da(`) with treesitter-aware matching and lookahead.

## Find (Telescope) -- `<leader>f`

| Key | Action |
|---|---|
| `<leader>ff` | Find files |
| `<leader>fg` | Live grep |
| `<leader>fb` | Find buffers |
| `<leader>fr` | Recent files |
| `<leader>fh` | Help tags |
| `<leader>fd` | Diagnostics |
| `<leader>fs` / `<leader>fS` | Document / workspace symbols |
| `<leader>fc` | Find word under cursor |
| `<leader>fk` | Find keymaps |
| `<leader>fG` | Git status (changed files) |
| `<leader>fR` | Resume last picker |
| `<leader>:` | Command palette |

## Harpoon -- `<leader>h`

| Key | Action |
|---|---|
| `<leader>ha` | Add current file |
| `<leader>hh` | Toggle quick menu |
| `<leader>1..4` | Jump to harpoon file 1-4 |
| `<C-S-p>` / `<C-S-n>` | Previous / next harpoon file |

## File explorer (Oil)

| Key | Action |
|---|---|
| `-` | Open parent directory in Oil |
| `<leader>e` | Open Oil in a floating window |
| `<CR>` | Open file/directory under cursor |
| `<C-v>` / `<C-s>` | Open in vsplit / split |
| `<C-p>` | Preview |
| `g.` | Toggle hidden files |
| `g?` | Show all Oil keymaps |

## Git -- `<leader>g`

| Key | Action |
|---|---|
| `]h` / `[h` | Next / previous hunk |
| `<leader>ghs` | Stage hunk |
| `<leader>ghr` | Reset hunk |
| `<leader>ghp` | Preview hunk |
| `<leader>ghb` | Blame line (full) |
| `<leader>gtb` | Toggle inline line blame |
| `<leader>ghd` | Diff this file |
| `<leader>gg` | Neogit status |
| `<leader>gc` | Neogit commit |
| `<leader>gd` | Diffview (working tree) |
| `<leader>gH` | File history (current file) |

## Code / LSP -- `<leader>c`

| Key | Action |
|---|---|
| `gd` / `gD` | Goto definition / declaration |
| `grn` * | Rename symbol |
| `gra` * | Code action |
| `grr` * | References |
| `gri` * | Goto implementation |
| `gO` * | Document symbols |
| `K` * | Hover documentation |
| `<C-s>` (insert) | Signature help |
| `<leader>cf` | Format buffer |
| `<leader>cd` | Line diagnostics float |
| `<leader>cl` | Toggle diagnostic virtual lines |
| `<leader>ch` | Toggle inlay hints |
| `[d` / `]d` | Previous / next diagnostic |

\* Neovim >=0.11 default keymap, not redefined by this config -- listed here
for discoverability.

## Diagnostics panel (Trouble) -- `<leader>x`

| Key | Action |
|---|---|
| `<leader>xx` | Workspace diagnostics |
| `<leader>xd` | Buffer diagnostics |
| `<leader>xs` | Symbols outline |
| `<leader>xl` / `<leader>xq` | Location list / quickfix list |
| `<leader>xr` | LSP references |

Inside the Trouble window: `/` filters by text, `s` cycles severity filters.

## Search & replace / splits -- `<leader>s`

| Key | Action |
|---|---|
| `<leader>sr` | Project-wide search & replace (grug-far) |
| `<leader>sw` | Search & replace word under cursor |
| `<leader>sv` / `<leader>sh` | Split vertically / horizontally |

## UI toggles / theme -- `<leader>u`

| Key | Action |
|---|---|
| `<leader>uc` / `<leader>uC` | Next / previous colorscheme |
| `<leader>up` | Interactive colorscheme picker |
| `<leader>un` | Dismiss notifications |

## Terminal -- `<leader>t`

| Key | Action |
|---|---|
| `<leader>tt` | Toggle floating terminal |
| `<Esc><Esc>` (terminal mode) | Exit terminal mode |

## Folding

| Key | Action |
|---|---|
| `zR` / `zM` | Open / close all folds |
| `zK` | Peek fold contents without opening it |

## Quickfix

| Key | Action |
|---|---|
| `]q` / `[q` | Next / previous quickfix item |

---

### Native motions this config deliberately does not touch or reuses only after they're fully superseded

- `f`/`t`/`;`/`,` (character motions) -- left completely alone; flash.nvim
  only claims `s`/`S`/`r`.
- `]m`/`[m` and `[c`/`]c` -- left as native Vim motions (method-jump
  heuristic; diff-mode change navigation). Treesitter's function/class jump
  uses `]f`/`[f` and `]C`/`[C` instead. See DOCUMENTATION.md "Keymap design".
- `s`/`S` -- legacy substitute-character/line shortcuts, fully superseded by
  `cl`/`cc` long before this config existed; reused for flash.nvim.
- `<Tab>` in normal mode doubles as `<C-i>` (jumplist forward) by default;
  this config remaps it to buffer-cycling. `<C-o>`/`<C-i>` remain the
  reliable way to move through the jumplist either way.
