# A Neovim IDE, from first principles

A bespoke Neovim configuration built around Rust, Lua, C/C++, and Zig
systems work, tuned for a monotone, transparent Hyprland desktop. Not a
distribution, not a fork of LazyVim/NvChad/Kickstart -- every choice below
was made (and argued with itself) specifically for this setup. The reasoning
behind every plugin lives in **[DOCUMENTATION.md](DOCUMENTATION.md)**; every
keybinding is indexed in **[KEYMAPS.md](KEYMAPS.md)**.

## Requirements

| Tool | Why | Notes |
|---|---|---|
| **Neovim >= 0.11** | floor version | **0.12+ strongly recommended** -- unlocks `pumborder`, `vim.ui.progress_status()`, and a few other niceties (all guarded, config still runs fine on 0.11) |
| **git** | plugin installs, Mason | |
| **A C compiler** (gcc or clang) + **make** | compiling `telescope-fzf-native` | |
| **tree-sitter-cli** (the `tree-sitter` command, >=0.25) | required by nvim-treesitter's `main` branch to build parsers -- it shells out to `tree-sitter build` itself now, it no longer drives the C compiler directly | Arch: `tree-sitter-cli` is a **separate package** from `tree-sitter` (the runtime lib) -- see below |
| **Node.js + npm** | `json-lsp`, `yaml-language-server`, and `bash-language-server` are npm-distributed; Mason needs `node`/`npm` on PATH to install them | |
| **ripgrep** (`rg`) | Telescope live grep, grug-far project search | |
| **fd** | fast file listing for Telescope | optional but recommended |
| **unzip**, **curl** or **wget** | Mason package downloads | |
| **A Nerd Font** | every icon in this config | see below |
| **wl-clipboard** (Wayland) or **xclip**/**xsel** (X11) | system clipboard (`unnamedplus`) | |

Language-specific (only needed for the languages you actually use):

| Language | Needs |
|---|---|
| Rust | `rustup`, then `rustup component add rustfmt clippy` (rust-analyzer itself is installed by Mason) |
| Zig | the `zig` compiler itself (from [ziglang.org](https://ziglang.org) or your package manager) -- `zls` wraps it and is installed by Mason, but doesn't replace it |
| C/C++ | your usual toolchain, plus a `compile_commands.json` (e.g. via CMake's `CMAKE_EXPORT_COMPILE_COMMANDS=ON`, or [bear](https://github.com/rizsotto/Bear)) for full clangd accuracy on non-trivial projects |

Everything else -- `rust-analyzer`, `lua-language-server`, `clangd`, `zls`,
`taplo`, `marksman`, `json-lsp`, `yaml-language-server`, `bash-language-server`,
`stylua`, `shfmt`, `shellcheck`, `clang-format`, `jq`, `yamlfmt` -- installs
itself automatically on first launch via Mason. Nothing to install by hand.

### On Arch (matches an existing Hyprland/kitty setup)

```sh
sudo pacman -S neovim git base-devel tree-sitter-cli nodejs npm ripgrep fd unzip wl-clipboard ttf-jetbrains-mono-nerd
```

`ttf-jetbrains-mono-nerd` keeps the editor's font consistent with a
kitty + JetBrains Mono terminal setup. Any Nerd Font works -- set
`g.have_nerd_font` in `lua/core/options.lua` to `false` if you'd rather not
patch a font at all (icons degrade to plain text, everything else still
works).

## Install

```sh
# back up any existing config
mv ~/.config/nvim ~/.config/nvim.bak 2>/dev/null

# extract this archive to ~/.config/nvim, then:
nvim
```

On first launch, lazy.nvim bootstraps itself, installs every plugin, and
Mason installs every LSP server/formatter/linter listed above. This takes a
minute or two and produces a lot of terminal output -- that's expected. Once
it settles, **quit and relaunch Neovim once** so treesitter's parser build
step and any plugins with a `build` step are fully in place, then run:

```vim
:checkhealth
```

to confirm Neovim, treesitter, LSP, and Mason are all green.

## Commands

**Plugin manager (`:Lazy`, or `<leader>L`)** -- the letters shown in its
header are its own sub-commands, work from inside the Lazy window:

| Key | Does |
|---|---|
| `I` | Install missing plugins |
| `U` | Update all plugins |
| `S` | Sync (install + clean + update in one pass) |
| `X` | Clean removed/unused plugins |
| `C` | Check for issues |
| `L` | Log -- see recent commits per plugin |
| `R` | Restore to the state in `lazy-lock.json` |
| `P` | Profile startup time |
| `D` | Debug info |

**Everything else, as Ex commands:**

| Command | Does |
|---|---|
| `:Mason` (or `<leader>M`) | LSP/formatter/linter manager |
| `:MasonUpdate` | Update Mason's own package index |
| `:TSUpdate` | Update all installed treesitter parsers |
| `:TSInstall <lang>` | Install one more parser |
| `:TSUpdate!` | Force re-check parser versions, bypassing the cache |
| `:TSRegistryUpdate` | Force-refresh the parser registry itself |
| `:Trouble diagnostics toggle` (or `<leader>xx`) | Workspace diagnostics panel |
| `:Telescope` | Browse every available picker |
| `:Neogit` (or `<leader>gg`) | Full git status/porcelain view |
| `:DiffviewOpen` (or `<leader>gd`) | Diff view |
| `:GrugFar` (or `<leader>sr`) | Project-wide search & replace |
| `:ConformInfo` | Show which formatter is active for the current buffer |
| `:ThemePick` (or `<leader>up`) | Interactive colorscheme picker |
| `:ThemeNext` / `:ThemePrev` (or `<leader>uc` / `<leader>uC`) | Cycle colorscheme |
| `:checkhealth` | Diagnose the whole setup |
| `:checkhealth nvim-treesitter` | Diagnose treesitter specifically (parser/CLI issues) |
| `:LspInfo` (native `:checkhealth vim.lsp` also works) | See attached LSP clients for the current buffer |

## Updating this config later

- `<leader>L` / `:Lazy` -> `S` to sync all plugins to latest.
- `:Lazy` -> `x` to see if anything is currently pinned/broken before a big update.
- New language? See "Adding a language" in [DOCUMENTATION.md](DOCUMENTATION.md) --
  it's a treesitter parser name, a `lsp/servers/<name>.lua` file, and (optionally)
  a `formatters_by_ft` entry. No architecture changes required.

## Structure

```
.
├── init.lua                    entry point -- load order only
├── lua/
│   ├── core/                   options, keymaps, autocmds, incremental selection
│   ├── config/                 lazy.nvim bootstrap
│   ├── plugins/                one file per feature area, lazy.nvim specs
│   ├── lsp/                    LSP orchestration + one file per language server
│   └── ui/                     theme switcher, statusline component helpers
├── README.md                    you are here
├── DOCUMENTATION.md             architecture + every decision explained
└── KEYMAPS.md                   full keybinding reference
```
