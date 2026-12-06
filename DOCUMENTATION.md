# Documentation

This is the "why" behind everything in this config. If you just want the
keybindings, see [KEYMAPS.md](KEYMAPS.md). If you just want to install it,
see [README.md](README.md). This document exists because the brief asked to
understand the architecture, not just receive code -- so it's organized to
be read top to bottom once, then used as a reference afterward.

## Contents

1. [Philosophy](#philosophy)
2. [Neovim version target](#neovim-version-target)
3. [Architecture](#architecture)
4. [Plugin manager](#plugin-manager)
5. [LSP](#lsp)
6. [Autocomplete](#autocomplete)
7. [Diagnostics](#diagnostics)
8. [Treesitter](#treesitter)
9. [Navigation](#navigation)
10. [File explorer](#file-explorer)
11. [Git](#git)
12. [UI](#ui)
13. [Theme and the theme switcher](#theme-and-the-theme-switcher)
14. [Editing](#editing)
15. [Terminal](#terminal)
16. [Formatting and linting](#formatting-and-linting)
17. [Keymap design](#keymap-design)
18. [What's deliberately absent](#whats-deliberately-absent)
19. [Trade-offs and known limitations](#trade-offs-and-known-limitations)
20. [Adding a language](#adding-a-language)

---

## Philosophy

Every plugin in this config had to answer one question: *does this do
something Neovim's own core can't already do reasonably well?* Neovim's core
has absorbed an enormous amount of functionality over the last three years
-- native LSP config, native diagnostics, native completion primitives,
native fold expressions, a global float border option, semantic tokens. A
config written in 2021 needed forty plugins to build an IDE. This one needs
roughly three dozen, and a third of those are single-purpose (one
colorscheme, one small utility) rather than framework-sized dependencies.
Where core Neovim already does the job, this config uses core Neovim. Where
it doesn't, it uses the one plugin that does it best -- not the two or three
that do it adequately.

## Neovim version target

**Floor: 0.11. Recommended: 0.12+ (currently 0.12.4, released July 2026).**

Neovim 0.11 (March 2025) is what makes the whole LSP section below possible
without `nvim-lspconfig.setup()` calls: `vim.lsp.config()`, `vim.lsp.enable()`,
`winborder`, and the `grn`/`gra`/`grr`/`gri`/`gO` default keymaps all shipped
there. Neovim 0.12 (March 2026) adds `pumborder`/`pummaxwidth` (a bordered,
width-capped completion menu to match everything else), `vim.ui.progress_status()`
(LSP progress for the statusline), and an experimental native `ui2` cmdline/
message layer that can replace `noice.nvim` outright (more on that below).
Every 0.12-only option in this config is guarded with
`vim.fn.has("nvim-0.12")`, so running on a 0.11 install degrades gracefully
instead of erroring.

## Architecture

```
lua/
├── core/      fundamental vim.opt/keymaps/autocmds -- zero plugin dependencies
├── config/    lazy.nvim bootstrap only
├── plugins/   one file per feature area; lazy.nvim plugin specs
├── lsp/       LSP orchestration (init.lua) + one file per language server
└── ui/        custom logic that spans multiple plugins or needs state
```

The rule of thumb: **plugins/** answers "what is installed and when does it
load" and stays a short, readable manifest. Anything with real logic --
state, persistence, a non-trivial algorithm -- gets pulled into **core/**,
**lsp/**, or **ui/** instead, so a plugin spec file is never more than about
a screen of code. Concretely: `lua/plugins/lsp.lua` is nine lines that name
five plugins; `lua/lsp/init.lua` is the ~90 lines that actually configure
them. `lua/plugins/theme.lua` just lists the available colorschemes;
`lua/ui/theme-switcher.lua` is where cycling, persistence, and the
transparency pass live.

## Plugin manager

**lazy.nvim.** This wasn't really a contested choice by 2026 -- it's the de
facto standard, has the best lazy-loading model (`event`/`cmd`/`keys`/`ft`
triggers, plus `require()`-triggered loading for anything not explicitly
declared lazy), and its startup profiler (`:Lazy profile`) is how you'd
actually verify the "excellent startup time" requirement rather than just
asserting it. Almost everything in this config is lazy-loaded by default
(`defaults.lazy = true` in `lua/config/lazy.lua`); the exceptions
(colorschemes, Oil, treesitter, snacks.nvim) all have a specific reason
documented in their own file for why they load eagerly.

## LSP

**Stack:** `mason.nvim` (v2) + `mason-lspconfig.nvim` (v2) + `nvim-lspconfig`
(present on runtimepath purely to supply default per-server configs) +
`mason-tool-installer.nvim` (non-LSP formatters/linters) + `schemastore.nvim`
(JSON/YAML schema catalog) + `nvim-navic` (winbar breadcrumbs).

This is a meaningfully different shape than the "install nvim-lspconfig,
call `lspconfig.rust_analyzer.setup({...})` for each server" pattern that
dominated Neovim configs through 2024. Since Neovim 0.11 shipped
`vim.lsp.config()`/`vim.lsp.enable()` as core APIs, `nvim-lspconfig` stopped
being a plugin you call -- it's now just a repository of default configs
that `vim.lsp.config()` reads from. `mason-lspconfig` v2 mirrors that shift:
it no longer hands you setup callbacks, it just auto-installs whatever's in
`ensure_installed` and calls `vim.lsp.enable()` on it. The result is that
`lua/lsp/init.lua` never touches `require("lspconfig")` at all -- every
server override is a `vim.lsp.config(name, {...})` call, and
`lua/lsp/servers/*.lua` is a directory of plain config tables, not a
directory of setup functions. Adding a language means adding a file and a
name to a list, not writing new orchestration code.

**Per-language choices**, all installed automatically:

- **Rust** -- `rust-analyzer`, configured for clippy-on-save and full cargo
  feature resolution. This is the one language where LSP-driven linting
  (clippy) is good enough that no separate `nvim-lint` entry is needed.
- **Lua** -- `lua-language-server`, pointed at `$VIMRUNTIME` so it
  understands the `vim.*` API without extra plugins (`vim` is not `nil`
  according to the linter, in other words).
- **C/C++** -- `clangd` with `--clang-tidy` and `--background-index`. Same
  reasoning as Rust: clangd's own tidy integration covers linting.
- **Zig** -- `zls`.
- **TOML** -- `taplo`. **Markdown** -- `marksman`. Both ship good defaults;
  no overrides needed.
- **JSON/YAML** -- `jsonls`/`yamlls`, both wired to `schemastore.nvim` for
  instant schema validation and completion against hundreds of known
  config formats (`package.json`, GitHub Actions workflows, `tsconfig.json`,
  and so on). `schemastore.nvim` is a data-only dependency (no runtime
  overhead of its own) and earns its place easily for anyone who touches
  CI config or structured data files regularly.
- **Bash** -- `bashls` for LSP features, `shellcheck` (via `nvim-lint`) for
  the linting bashls doesn't provide on its own, `shfmt` for formatting.

**Semantic highlighting, rename, references, hover, code actions, goto
implementation, document symbols** all come from Neovim's own LSP client and
its 0.11+ default keymaps (`grn`, `gra`, `grr`, `gri`, `gO`) -- there's
nothing to configure. This config adds exactly two keymaps on top: `gd`
(Neovim doesn't claim this one by default, specifically to avoid silently
overriding the vim-native `gd` motion, so it's added deliberately rather than
by omission) and insert-mode `<C-s>` for signature help. **Inlay hints**
auto-enable per-buffer for any server that supports them, with `<leader>ch`
to toggle. **Breadcrumbs** (`module > impl Foo > fn bar` in the winbar) come
from `nvim-navic`, attached only to buffers whose LSP client can actually
supply a symbol outline.

## Autocomplete

**blink.cmp**, not `nvim-cmp`. As of 2026 this isn't really a close call
anymore: blink.cmp ships LSP/path/snippet/buffer sources built in (no
`cmp-buffer`/`cmp-path`/`cmp-nvim-lsp` glue plugins to maintain), updates on
every keystroke with sub-5ms overhead against nvim-cmp's ~60ms debounce, and
has become the default completion engine in LazyVim. It's also the reason
this config needs no separate snippet engine: blink.cmp's own snippet source
loads `friendly-snippets`' VS Code-style snippet collection directly, so
there's no LuaSnip dependency to keep in sync.

Configuration choices worth calling out: `keymap.preset = "super-tab"`
(`<Tab>`/`<S-Tab>` cycle, `<CR>` accepts) matches the muscle memory of
JetBrains/VS Code rather than `nvim-cmp`'s traditional `<C-n>`/`<C-p>`.
`fuzzy.implementation = "prefer_rust_with_warning"` uses blink's SIMD Rust
matcher (`frizbee`) when a prebuilt binary is available for the platform,
falling back to pure Lua with a warning rather than failing outright.
`use_nvim_cmp_as_default = false` keeps blink's own denser, icon-forward
menu layout instead of imitating `nvim-cmp`'s visual style -- there's no
reason to make blink look like the thing it replaced. Pinned to
`version = "1.*"`: v2 is under active development with breaking changes, and
"stable for the next five years" outranks being on the bleeding edge here.

## Diagnostics

The *look* of diagnostics -- signs, underline, virtual text, floating
windows -- is entirely `vim.diagnostic.config()` in `lua/lsp/init.lua`.
No plugin required; this has been a fully-featured native API since Neovim
0.10. Virtual text is on by default (one line per error, `source = "if_many"`
so it only names the server when more than one is attached); virtual
*lines* (the fuller, multi-line rendering) is off by default because it's
genuinely noisy in dense code with several diagnostics per screen, but one
keypress away via `<leader>cl`.

**Trouble.nvim** is the one diagnostics plugin, and its job is narrow and
specific: it's the persistent, filterable, searchable *panel* the brief
asks for -- workspace-wide or buffer-scoped, plus the same panel UI reused
for the quickfix list, location list, and LSP references. Inside the Trouble
window, `/` filters by text and severity filters are built in -- this is
where "filtering," "searching," and "severity filtering" from the brief are
satisfied, on top of (not instead of) the native diagnostic look above.

## Treesitter

**`neovim-treesitter/nvim-treesitter`, `main` branch** -- not the plugin's
original repository. Some context, because this materially affects anyone
maintaining this config long-term: `nvim-treesitter/nvim-treesitter`
underwent a full, intentionally-incompatible rewrite on its `main` branch,
then the maintainer **archived the repository entirely in April 2026** (it's
now permanently read-only). `neovim-treesitter/nvim-treesitter` is an
actively-maintained fork that kept the exact same rewritten API but replaced
the frozen, bundled parser/query list with a distributed community registry
-- so language support keeps receiving updates. Functionally it's a drop-in
replacement; only the git remote in `lua/plugins/treesitter.lua` differs
from what most tutorials still show.

The rewrite itself is a good thing even with the archival drama attached:
highlighting, folding, and indentation are now thin wrappers around
`vim.treesitter.start()`/`vim.treesitter.foldexpr()`/`.indentexpr()` --
native Neovim functions that have existed since 0.9 -- rather than a
plugin-owned module system. That's exactly the "use core Neovim where it's
sufficient" philosophy this whole config follows.

**One casualty of the rewrite:** the old `incremental_selection` module was
dropped outright. The rewrite's own design rationale explicitly called it "a
proof-of-concept for non-highlighting uses of tree-sitter" rather than a
real feature, and suggested reimplementing it directly on `vim.treesitter`
if you still wanted it. `lua/core/incremental-selection.lua` does exactly
that in about 50 lines: expand the visual selection to the node's parent,
walk back down a small stack to shrink. Zero dependencies, and nothing
upstream that can ever break it out from under you.

**Rainbow delimiters, without the rainbow.** The brief's theme requirements
(monotone, no neon, not colourful) and its treesitter requirements ("rainbow
delimiters if they genuinely improve readability") are in tension -- literal
rainbow colors would break the palette. The resolution: `rainbow-delimiters.nvim`
is configured with five custom highlight groups
(`RainbowDelimiterMuted1..5`) that `lua/ui/theme-switcher.lua` maps to a
grayscale/blue-grey luminance ramp instead of hue. You still get a depth cue
for deeply nested Rust generics or C++ template brackets; you don't get a
Christmas tree. If you'd rather have no bracket coloring at all, delete the
`rainbow-delimiters.nvim` block from `lua/plugins/treesitter.lua` -- nothing
else depends on it.

**Text objects** are split across two tools on purpose:
`nvim-treesitter-textobjects` owns the things that need a real syntax tree
(`af`/`if` function, `ac`/`ic` class, `]f`/`[f` jump to next function) while
`mini.ai` (see [Editing](#editing)) owns general-purpose objects (quotes,
brackets, arguments) that don't need per-language queries. Note the
`]f`/`[f` and `]C`/`[C` motions -- not the more common `]m`/`[m` and
`]c`/`[c` you'll see in most tutorials. That's deliberate: `]m`/`[m` and
`[c`/`]c` are pre-existing native Vim motions (method-jump heuristic, and
diff-mode next/previous change respectively), and this config's keymap
philosophy explicitly prioritizes not silently shadowing a native motion --
see [Keymap design](#keymap-design).

**nvim-ufo** is the one purely cosmetic treesitter add-on here: a real
preview of a fold's contents before you open it. Folding a 300-line `impl`
block or `match` statement and seeing what's actually inside via `zK` is a
genuine time-saver that native folding alone doesn't provide.

## Navigation

**Telescope**, not `snacks.picker`. `snacks.picker` is newer and is folke's
own picker, but Telescope has a much larger, more mature extension ecosystem
(`telescope-fzf-native` for native-speed fuzzy matching,
`telescope-ui-select` for routing `vim.ui.select` through it) and years more
battle-testing. Given this config already pulls in `snacks.nvim` for other
utilities, running its picker too would mean two competing picker UIs for no
functional gain -- so Telescope stays the single, consistent picker for
everything (files, grep, symbols, buffers, diagnostics, git status,
commands, keymaps).

**Harpoon** (the `harpoon2` branch) for the fast subset of navigation
Telescope isn't built for: pin 2-4 files you're bouncing between constantly
(a shader, its header, its test) and jump to them with one keypress, no
fuzzy search step in between.

## File explorer

**Oil.nvim**, and no traditional sidebar tree (`neo-tree.nvim`/`nvim-tree.lua`)
at all -- this is the one place the brief explicitly invited a stronger
opinion, so here it is in full. A sidebar tree is a second, permanently-open
window with its own scroll position, its own selection state, and its own
notion of "current directory" that has to stay in sync with whatever buffer
you're actually editing. Oil.nvim's model is different: a directory *is* a
normal buffer. You navigate it with the same motions you already use in
every other buffer, you rename a file by editing its name and saving
(`:w`), you delete a file by deleting its line, you create one by typing a
new line. There's no special tree UI to learn, no separate keymap
namespace, and no second window competing for space in an already
keyboard-driven, tiling-window-manager-first workflow (Hyprland). The
trade-off: Oil doesn't have neo-tree's always-visible git-status gutter out
of the box. Rather than pull in an extra, less-mature companion plugin
(`oil-git-status.nvim`) just to recreate that, this config leans on
`gitsigns.nvim`'s in-buffer signs (visible the moment you open a file) and
Telescope's `git_status` picker (`<leader>fG`, a project-wide changed-files
view) to cover the same need with tools already in the stack.

## Git

**gitsigns.nvim** and **neogit** deliberately split the work rather than
overlapping: gitsigns owns the fast, in-buffer hunk workflow (stage/reset/
preview/blame a hunk without leaving the file you're editing) while neogit
owns whole-repository operations (staging views, commits, branches, rebase)
in a magit-style buffer. **diffview.nvim** backs both of them for the actual
diff rendering and file-history views. Three plugins, but each owns a
non-overlapping slice of "git integration" rather than three plugins fighting
to be the one true git UI.

## UI

**lualine.nvim** for the statusline -- still the most widely adopted,
fastest, and most themeable option; `theme = "auto"` means it re-derives its
colors from whatever colorscheme is currently active, which matters a lot
given this config has four of them. **bufferline.nvim** for the tabline,
since juggling many open files across a large codebase is exactly the case
a visual buffer list earns its keep.

**snacks.nvim** is the single biggest "native-over-plugin, but also
plugin-over-many-plugins" decision in this config. It's one dependency that
replaces what would otherwise be five or six separate ones:

| snacks module | replaces |
|---|---|
| `notifier` | `nvim-notify` |
| `indent` | `indent-blankline.nvim` |
| `bigfile` / `quickfile` | ad hoc large-file/binary-file handling |
| `words` | a standalone LSP-reference-highlight plugin |
| `terminal` | `toggleterm.nvim` (see [Terminal](#terminal)) |

Two snacks modules are **deliberately not enabled**: `dashboard` (a splash
screen adds no functional value over opening straight into your last file
or session -- the brief explicitly asked to avoid exactly this) and
`picker`/`explorer` (Telescope and Oil already own those jobs; running two
pickers or two explorers side by side is duplication, not choice).
`indent.animate` is off for the same "avoid gimmicks" reason -- static
guides, no motion.

**which-key.nvim** ties the whole keymap system together: every `<leader>`
group declared in this config shows up as a labeled popup the moment you
pause mid-chord, which is what makes a keybinding system "discoverable"
rather than something you have to memorize from a cheat sheet on day one.

## Theme and the theme switcher

One hundred and forty-four colorschemes now: the original four this config
was designed around (charcoal/blue-grey, strictly monotone), the fifteen
added straight after them, and everything accumulated since. All of them
are declared in exactly two places:

- `lua/plugins/theme.lua` -- where a colorscheme *comes from*: one lazy.nvim
  spec block per plugin (54 of them), each with a comment giving the exact
  `:colorscheme` name it registers (several don't match their repo name) and
  listing the other names the same plugin ships.
- `M.themes` in `lua/ui/theme-switcher.lua` -- one
  `{ name = "...", label = "..." }` line per colorscheme, in the order
  `<leader>uc` cycles through them and `<leader>up` lists them. This is the
  only list the switcher, the picker, and persistence ever read.

**The original four**, all charcoal/blue-grey, all reasonably different in
*mood* while staying inside the "professional Linux workstation, not gamer
RGB" brief:

- **Nordic** (default) -- cool blue-grey, closest to a "no personality, just
  clean" baseline.
- **Kanagawa (Dragon variant)** -- specifically the desaturated, low-contrast
  variant of Kanagawa; the `wave`/`lotus` variants that ship by default are
  noticeably warmer and brighter than the brief calls for, so this config
  pins `dragon` explicitly rather than taking Kanagawa's own default.
- **Oxocarbon** -- IBM Carbon's dark palette; the coolest and most
  minimal-feeling of the four.
- **No Clown Fiesta** -- the most aggressively muted option, for the days
  you want zero syntax personality at all (the plugin's name is a joke about
  exactly the "clown fiesta" of color this whole brief is trying to avoid).

**The other fifteen** are broader, more popular, more colorful territory --
Tokyonight (Moon), Catppuccin (Mocha), Gruvbox (hard contrast), Everforest,
Carbonfox (the nightfox.nvim family's own monotone-leaning variant),
Onedark, Rose Pine (Moon), GitHub Dark Dimmed, Dracula, Sonokai (Shusia),
Material (Deep Ocean), Moonfly, Ayu (Mirage), VS Code Dark, and Zenwritten
(part of the `zenbones.nvim` family -- arguably the closest thing on this
extended list to the spirit of the original four: deliberately low-color
and built for exactly this kind of brief). Pick whichever mood fits a given
day; `<leader>up`'s picker is the fastest way to browse all one hundred and
forty-four without memorizing names.

**Everything after that** comes in four shapes, and those shapes are also
the three ways of adding one more (below):

- **Standalone plugins**, one spec block and one switcher line each:
  gruvbox-material, edge, nord, nightfly, iceberg, seoul256, jellybeans,
  badwolf, molokai, monokai, monokai_pro, one_monokai, hybrid, minimalist,
  one, afterglow, PaperColor, lucius, landscape, night-owl, neosolarized,
  adwaita, ofirkai, codedark, tender, srcery, alduin, despacio, gotham,
  gruvbox8, oh-lucy, blue-moon, quantum and darcula.
- **Extra colorschemes from plugins already declared**, which cost no new
  plugin at all: the nightfox family adds nightfox/nordfox/terafox/duskfox/
  dawnfox/dayfox beside carbonfox; zenbones.nvim alone ships twelve; and
  there are four catppuccin flavours, six github themes, five materials,
  kanagawa's wave/lotus, tokyonight's night/storm/day, rose-pine's
  main/dawn, dracula-soft, ayu-dark/ayu-light, no-clown-fiesta's dim and
  light, seoul256-light, gotham256, gruvbox8's three contrasts,
  oh-lucy-evening, ofirkai-darkblue and goodwolf.
- **base16**: `RRethY/nvim-base16` is a single plugin that ships *every*
  base16 scheme as its own `colors/base16-*.vim` file -- ~430 of them. 31
  are wired into the switcher, and adding another is the two-line case #2
  below with no install.
- **No plugin at all** (13): seven colorschemes Neovim's own runtime ships
  (habamax, quiet, sorbet, industry, lunaperche, retrobox, unokai) and six
  that arrive with mini.nvim, which this config already installs for its
  editing modules (minicyan, minischeme, minispring, miniautumn, minisummer,
  miniwinter). They need no spec block -- they are on runtimepath from the
  moment Neovim starts.

**Adding to it** -- three cases, all of them two lines or fewer:

1. *A colorscheme that needs a new plugin:* a spec block in
   `lua/plugins/theme.lua` (copy a neighbouring one, put
   `-- :colorscheme <name>` above it) plus a
   `{ name = "<colorscheme-name>", label = "..." }` line in `M.themes`.
2. *Another colorscheme a plugin already listed ships:* just the `M.themes`
   line. The comment on that plugin's block in `theme.lua` lists the names
   it provides.
3. *A colorscheme that needs no plugin* (Neovim runtime, or something
   mini.nvim already ships): again just the `M.themes` line.

`name` has to be the exact string the plugin registers as `:colorscheme
<name>` -- check the plugin's README if unsure; several of the original
fifteen don't match their repo name (`nightfox.nvim` registers `carbonfox`,
not `nightfox`), and at least one is camel-cased (`PaperColor`). A wrong
name is cheap to find: run `:colorscheme <candidate>` on the command line,
or just pick the theme and read the switcher's "failed to load"
notification. Nothing else needs to change; the switcher, the cycle order,
persistence and the transparency pass all key off that one list.

The only optional extra is an entry's `before` callback, a function run
immediately before `:colorscheme` for the rare theme that mutates plugin
state the base name doesn't reset: `material` re-pins `vim.g.material_style`
to `deep ocean` (its `material-darker`/`-palenight`/... siblings overwrite
it), `no-clown-fiesta` re-pins its palette and styles, and `ayu` re-sets
`mirage` after `ayu-dark`/`ayu-light` have turned it off. Everything else
is a plain one-liner.

**Why fifty-four colorscheme plugins doesn't cost fifty-four colorschemes'
worth of startup time:** every entry in `lua/plugins/theme.lua` is
`lazy = true` (this config's default), not eagerly loaded. lazy.nvim has a
built-in feature specifically for this: a colorscheme-providing plugin
auto-loads the moment `vim.cmd.colorscheme(name)` actually runs, with no
`event`/`cmd`/`keys` trigger needed. Since every theme switch already goes
through exactly that call (see `M.apply` below), only the one theme
actually in use for a given session ever gets loaded onto runtimepath --
adding a hundred-and-fortieth colorscheme costs nothing at startup, it only
costs something the moment you actually switch to it. (All 144 were applied
one after another in a headless run to verify each loads and each renders
its foreground the way it claims to.)

**Every theme gets the same transparency treatment** regardless of whether
its own plugin has a working `transparent` option at all (most of the other
140 don't even offer one -- that's fine).
Applied by `lua/ui/theme-switcher.lua` rather than trusted to each plugin:
after every `:colorscheme` (and every `WinEnter`, so newly-opened plugin
floats get caught too), an autocommand scans *every currently-defined
highlight group* and clears the background on anything matching a
"surface" pattern -- `Normal`/`NormalNC`, anything with `Float` or
`Border` in its name, anything ending in `Normal` (which is what most
plugins name their float's background group -- `TelescopeNormal`,
`TelescopePromptBorder`, `BlinkCmpMenuBorder`, `MasonNormal`, `LazyNormal`,
and so on), plus window chrome (statusline/tabline/sign column/separators).
It's pattern-based rather than a fixed list of exact group names on
purpose: new plugins -- and new colorschemes -- get covered automatically
instead of needing a new line added here every time one is installed. A
short exclusion list (`Sel`, `Visual`, `Search`, `Match`, scrollbar groups)
keeps anything that signals selection or a match from losing its fill --
those need to stay visible even in an otherwise fully transparent UI. This
is *why* the other 140 themes didn't each need their own carefully
verified transparency option: the sweep forces it regardless, so even a
theme with no transparency option of its own, or a slightly different
option name than this config guessed, still ends up fully see-through,
borders included. To keep the list honest, every switch also pins
`vim.g.colors_name` to the name that was actually asked for (a couple of
plugins hard-code a base name instead of the variant's, which would
otherwise confuse the cycle counter), and normalises `'background'` to dark
first so a theme that picks a light/dark variant off that option can't
inherit the previous theme's setting.

**The fourteen light themes are the one exception to the sweep.** Dark text
on your (dark, Hyprland-blurred) terminal is unreadable, so after a light
colorscheme loads -- detected by looking at the actual `Normal` background
luminance, not by trusting the label -- the sweep works in reverse: instead
of taking backgrounds away, it *refills* every surface group the theme's
own transparency option already blanked, using the theme's own light
surface colour, and the muted-rainbow ramp flips to a darker set that still
contrasts on a light ground. Every light theme is labelled "(light)" in the
picker so you can tell them apart at a glance, and switching away from one
goes straight back through the normal dark sweep.

**Switching:** `<leader>uc`/`<leader>uC` cycle forward/back, `<leader>up`
opens an interactive picker (routed through `vim.ui.select`, which means it
renders via `telescope-ui-select` for a look consistent with the rest of the
UI). The active theme is written to
`stdpath("state") .. "/nvim-theme.json"` and restored on the next launch --
a plain JSON file, not a plugin's opaque cache, so it's easy to inspect or
reset by hand if needed.

## Editing

**mini.nvim** (`mini.pairs`, `mini.surround`, `mini.ai`) instead of three
separate plugins (an autopairs plugin, a surround plugin, a text-objects
plugin). One repository, one well-regarded maintainer, one update cadence,
for three focused features that don't need to be three separate
dependencies.

**No commenting plugin.** Neovim 0.10+ ships native `gc`/`gcc` (mapped from
`'commentstring'`, which every filetype in this config's target list already
sets correctly via Neovim's own runtime `ftplugin` files). A dedicated
commenting plugin only earns its keep for multi-language embedded documents
(JSX-in-JS, PHP-in-HTML) where the comment syntax changes mid-buffer -- none
of this config's target languages (Rust/Lua/C/C++/Zig/TOML/Markdown/JSON/
YAML/Bash) have that problem, so there's nothing for a plugin to add.

**flash.nvim** for motions -- the current standard for label-based
jump-to-any-visible-location, replacing the older `hop.nvim`/`lightspeed.nvim`
generation. `f`/`t`/`;`/`,` are left completely untouched
(`modes.char.enabled = false`); flash only claims `s`/`S`/`r`, which were
Vim's legacy single/multi-character substitute shortcuts -- both fully
superseded by `cl`/`cc` long before this config existed, so nothing of value
is lost.

**grug-far.nvim** for project-wide search and replace with a live preview
buffer you can edit before committing -- this is the "better replace" the
brief asks for beyond single-buffer `:s` (which already gets a live preview
of its own via `inccommand = "split"`, no plugin needed for that half).

## Terminal

**Included**, via `snacks.nvim`'s `terminal` module -- not a separate
plugin like `toggleterm.nvim`. The value case: quick commands (`cargo check`,
`git status`, a one-off script) without leaving the editor's window layout,
which matters even on a fully tiling Hyprland setup where spawning a new
terminal is one keypress away but *does* cost you your current split
arrangement. The zero-extra-plugin-weight framing matters too: since
`snacks.nvim` is already a dependency for notifications/indent-guides/etc,
the floating terminal is a config option on an existing dependency, not a
new one.

## Formatting and linting

**conform.nvim** for formatting, **nvim-lint** for the linting LSP doesn't
already provide. The `nvim-lint` footprint here is intentionally small
(Bash/`shellcheck` only) -- Rust (clippy, via rust-analyzer),
C/C++ (clang-tidy, via clangd), and Lua (lua-language-server's own
diagnostics) all already lint through their LSP client, and running a
second, separate linter over the same file would just be duplicated,
possibly-conflicting output. `format_on_save` checks a buffer-local
*and* global escape hatch (`:FormatDisable` / `:FormatDisable!`,
see `lua/core/autocmds.lua`) for the rare file that needs manual formatting
control.

## Keymap design

`<leader>` groups map to one letter each, and which-key surfaces every group
the moment you pause: `f` find, `g` git, `c` code, `h` harpoon, `b` buffer,
`s` split/search-replace, `t` terminal, `u` UI toggles/theme, `x` diagnostics.
Native Vim motions are treated as load-bearing, not free real estate:
this config repeatedly chooses a slightly-less-conventional key over the
"everyone uses this" choice specifically to avoid shadowing something
Neovim already does. Two concrete examples, both covered in more depth
above: `]f`/`[f` instead of the treesitter-textobjects default `]m`/`[m`
(native method-jump heuristic), and `]C`/`[C` instead of `]c`/`[c` (native
diff-mode change navigation, which matters a lot given diffview/neogit are
both in this stack). Where a native mapping genuinely is legacy and
fully superseded (`s`/`S` for substitute-character/line, `Tab` doubling as
`<C-i>` in the jumplist), this config does claim the key -- `<C-o>` remains
available for jumplist navigation either way.

## What's deliberately absent

- **noice.nvim / nui.nvim** -- Neovim 0.12's own `winborder`/`pumborder`
  options and (experimental) native `ui2` cmdline/message layer cover the
  large majority of what noice.nvim exists for: rounded floats everywhere,
  a clean cmdline, LSP progress in the statusline. This config uses the
  stable half of that (the border options, always on) and leaves the
  experimental `ui2` layer opt-in rather than default -- see
  [Trade-offs](#trade-offs-and-known-limitations).
- **dressing.nvim** -- superseded by native `vim.ui.input` (which already
  respects `winborder`) plus `telescope-ui-select` for `vim.ui.select`.
- **A startup dashboard** -- explicitly excluded per the brief; adds a
  splash screen with no functional benefit over opening straight into your
  last file/session.
- **Any AI/LLM plugin** -- explicitly excluded per the brief.
- **null-ls.nvim / none-ls.nvim** -- archived/legacy; `conform.nvim` +
  `nvim-lint` split their two responsibilities more simply and are both
  actively maintained.

## Trade-offs and known limitations

- **Treesitter-based indentation is marked "experimental" upstream.** It's
  enabled here because it's a meaningful improvement over `smartindent` for
  Rust/C++/Zig's brace and match-arm styles, but if you hit an indentation
  edge case, the fix is a one-line revert in
  `lua/plugins/treesitter.lua` (delete the `indentexpr` line in the
  `FileType` autocommand) back to plain `smartindent`.
- **The muted rainbow-delimiter ramp is a judgment call, not a measurement.**
  The five hex values in `lua/ui/theme-switcher.lua` are a reasonable
  blue-grey progression, not something picked via a contrast-ratio tool --
  tweak `ramp` there directly if you want more or less separation between
  nesting levels.
- **Native `ui2` (Neovim 0.12) is not enabled by default.** It's marked
  experimental upstream, and "stable" is one of this config's explicit
  requirements, so it's left off. If you want to try it: `require('vim._core.ui2').enable()`
  in `init.lua` is the entire opt-in.
- **Oil's git-status story is indirect** (gitsigns + Telescope, rather than
  an inline gutter column) -- see [File explorer](#file-explorer) for the
  reasoning. If that ends up mattering more than expected in daily use,
  `oil-git-status.nvim` is a small, additive plugin to layer on top later.

## Adding a language

1. Add the treesitter grammar name to the `languages` list in
   `lua/plugins/treesitter.lua`.
2. Create `lua/lsp/servers/<name>.lua` returning a `vim.lsp.config()`-shaped
   table (or just `return {}` to take nvim-lspconfig's default).
3. Add `"<name>"` to the `servers` list in `lua/lsp/servers/init.lua`.
4. If it needs a formatter, add an entry to `formatters_by_ft` in
   `lua/plugins/formatting.lua` (and the formatter's Mason package name to
   `tools()` in `lua/lsp/servers/init.lua` if Mason can install it).

No other file needs to change -- that's the whole point of the
`lsp/servers/` split.
