# thinky-nvim

The **Neovim layer** of the [thinky](../thinky) rice, packaged as a standalone, independently-deployable sibling repo — same pattern as [thinky-halmak](../thinky-halmak). Kanagawa wave, IoskeleyMono, and a keymap model built for Halmak.

Three design decisions everything else hangs off:

1. **[nuclear-option.nvim](https://github.com/kaievns/nuclear-option.nvim) owns the keys.** The physical-position, layout-translated keymap (developed as a sibling repo at `~/projects/nuclear-option.nvim`, loaded through lazy.nvim's dev mode). Every other plugin here is chosen to define **zero global keymaps**, so there is nothing to fight — no distro, no override wars, no load-order races. This config only adds a `<leader>` (Space) chrome layer — pickers, git, LSP, Claude — in `lua/keymaps.lua`; each of those binds is a migration candidate into nuclear-option's `mappings/` as the design matures.
2. **Claude Code over the real IDE protocol.** [claudecode.nvim](https://github.com/coder/claudecode.nvim) runs the same WebSocket/MCP server the official VS Code extension uses: in-editor diff review, live selection streaming, file at-mentions, LSP diagnostics access. Not a terminal wrapper.
3. **Servers from pacman, not mason.** LSP servers/formatters are system packages (`packages/`), the same source-of-truth convention as the thinky repo — its `pacman -Qqen` regen picks them up automatically.

## What's inside

| Piece | Choice |
|---|---|
| Keymaps | **nuclear-option.nvim** (dev mode) — Halmak, physical-position |
| Colors | **kanagawa.nvim** (wave, transparent, `dimInactive`) — the palette the whole rice derives from |
| Completion | **blink.cmp** `1.*` (super-tab, no ghost text) |
| LSP | native `vim.lsp.enable()` + nvim-lspconfig defs + **lazydev** for plugin hacking |
| Treesitter | nvim 0.12 native `vim.treesitter.start()`; frozen nvim-treesitter `main` as parser manager |
| Picker / explorer / lazygit | **snacks.nvim** — `Snacks.lazygit` auto-themes lazygit from the colorscheme |
| Claude | **claudecode.nvim** — IDE protocol, snacks terminal, right split |
| Chrome | gitsigns · lualine (global, kanagawa) · mini.icons · which-key (helix) · render-markdown |
| Motion | flash.nvim installed but unbound — reserved for nuclear-option's Flash key |

## Layout

```
thinky-nvim/
├── packages/
│   ├── pacman.txt          # ripgrep · fd · fzf · lazygit · tree-sitter-cli · LSP servers · formatters
│   └── aur.txt             # fish-lsp
├── config/nvim/            # -> ~/.config/nvim (the repo owns that dir)
│   ├── init.lua            # leader, lazy bootstrap, module wiring
│   ├── lazy-lock.json      # committed — reproducible plugin set
│   └── lua/
│       ├── options.lua     # numbers, scrolloff=8, undofile, wl-clipboard, …
│       ├── plugins.lua     # ALL plugin specs (single file, by design)
│       ├── lsp.lua         # vim.lsp.enable, gated on installed binaries
│       └── keymaps.lua     # the <leader> chrome layer
└── scripts/
    ├── bootstrap.sh        # packages · deploy · headless plugin+parser sync
    └── deploy.sh           # fast iterate: replace ~/.config/nvim
```

## Install

On the booted Arch box (with [thinky](../thinky) conventions in place):

```bash
sudo ./scripts/bootstrap.sh
```

Clone [nuclear-option.nvim](https://github.com/kaievns/nuclear-option.nvim) alongside (`~/projects/nuclear-option.nvim`) to hack on it live; without it, lazy.nvim falls back to the GitHub copy.

## Iterating

```bash
sudo ./scripts/deploy.sh    # replace ~/.config/nvim with the repo copy
```

Plugin set changes: edit `lua/plugins.lua`, then inside nvim `:Lazy sync` and commit the updated `lazy-lock.json`. nuclear-option changes need no deploy at all — it loads straight from `~/projects/nuclear-option.nvim`.

## Claude Code

`<Space>aa` toggles Claude in a right split (`<Space>af` focus, `<Space>ar` resume, `<Space>am` model). Send context: visual `<Space>as` sends the selection; normal `<Space>as` adds the buffer. Claude's proposed edits open as native diffs: **`:w` accepts, `:q` rejects** — which means nuclear-option's CUA binds `<C-s>` / `<C-q>` double as accept/reject. The IDE server starts automatically; an external `claude` (separate foot window) can attach with `/ide` or `claude --ide` from the same project dir.

## Notes & conventions

- **Halmak interplay** (see [thinky-halmak](../thinky-halmak)): vim Ctrl-chords land on physical QWERTY positions via kanata's QWERTY-on-mod — that's why nuclear-option runs with `convert_ctrls = false`. Continuous cursor travel is the kanata NAV layer (hold Space → real arrow keys, full auto-repeat); nuclear's letter nav is for discrete hops — Halmak letters on home-row-mod keys (`s h n t a e o i`) don't auto-repeat by design.
- **Space leader vs Space-NAV**: kanata's tap-hold resolves a fast `Space→key` roll as a tap, so the leader works; if a slow leader chord ever fires NAV instead, tap deliberately or revisit the 200 ms threshold in kanata.kbd.
- **Mac authoring**: this repo deploys by copy on the laptop; on the Mac, point nvim at it without touching `~/.config/nvim` (the old experiment) via `XDG_CONFIG_HOME` indirection or a symlink once retired. LSP gating means missing servers just stay off.
- No mason, no copilot, no ghost text, no telemetry-bearing plugins; `checker` polling off.
