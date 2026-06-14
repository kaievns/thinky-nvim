-- Consolidated plugin spec. Every plugin here is chosen to define NO global
-- keymaps — nuclear-option.nvim owns the keys; lua/keymaps.lua adds the
-- <leader> chrome layer on top.
return {
  -- ── the keymap owner ──────────────────────────────────────────────────
  -- Physical-position keymap, translated to Halmak. Developed as a sibling
  -- repo (~/projects/nuclear-option.nvim) via lazy's dev mode.
  -- convert_ctrls/alts stay false ON PURPOSE: kanata's QWERTY-on-mod already
  -- converts Ctrl/Alt chords to physical QWERTY positions at the firmware
  -- level, so nvim receives them pre-converted.
  {
    "kaievns/nuclear-option.nvim",
    dev = true,
    lazy = false,
    priority = 900,
    opts = {
      layout = "halmak",
      convert_ctrls = false,
      convert_alts = false,
    },
  },

  -- ── colorscheme ───────────────────────────────────────────────────────
  -- The rice's palette originates from this plugin (wave's sumiInk3 #1f1f28
  -- is foot's background). Transparent so foot's alpha 0.90 shows through.
  {
    "rebelot/kanagawa.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      theme = "wave",
      transparent = true,
      dimInactive = true,
      commentStyle = { italic = false },
      keywordStyle = { italic = false },
      colors = {
        theme = { all = { ui = { bg_gutter = "none" } } },
      },
      -- dimInactive alone gives inactive splits an OPAQUE bg_dim background;
      -- the rice wants "dim, transparent": keep the dimmed foreground, drop the bg
      overrides = function(colors)
        return { NormalNC = { fg = colors.theme.ui.fg_dim, bg = "none" } }
      end,
    },
    config = function(_, opts)
      require("kanagawa").setup(opts)
      vim.cmd.colorscheme("kanagawa")
    end,
  },

  -- ── treesitter (nvim 0.12 native API; the plugin is a parser manager) ──
  -- nvim-treesitter was archived 2026-04; the frozen main branch still works
  -- as a parser installer on 0.12. Watch for a successor through 0.13.
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      -- one list, also consumed headlessly by scripts/bootstrap.sh
      vim.g.thinky_ts_parsers = {
        "bash", "c", "css", "diff", "dockerfile", "fish", "gitcommit", "go",
        "hcl", "html", "javascript", "json", "kdl", "lua", "markdown",
        "markdown_inline", "python", "query", "regex", "rust", "terraform",
        "toml", "typescript", "vim", "vimdoc", "yaml",
      }
      require("nvim-treesitter").install(vim.g.thinky_ts_parsers)
      -- no separate jsonc parser on the frozen main branch; json handles it (waybar config.jsonc)
      vim.treesitter.language.register("json", "jsonc")
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("thinky-treesitter", { clear = true }),
        callback = function(ev)
          pcall(vim.treesitter.start, ev.buf) -- no parser -> silently plain
        end,
      })
    end,
  },

  -- ── LSP definitions (activation lives in lua/lsp.lua) ─────────────────
  -- Servers come from pacman (packages/pacman.txt), not mason: single source
  -- of package truth, same convention as the thinky repo.
  { "neovim/nvim-lspconfig", lazy = false },

  -- proper lua_ls workspace for this config + nuclear-option development
  {
    "folke/lazydev.nvim",
    ft = "lua",
    opts = {
      library = {
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
      },
    },
  },

  -- ── completion ────────────────────────────────────────────────────────
  -- v2 is imminent with breaking changes — stay on 1.x until it settles.
  {
    "saghen/blink.cmp",
    version = "1.*",
    event = { "InsertEnter", "CmdlineEnter" },
    opts = {
      keymap = {
        preset = "super-tab", -- Tab accepts/selects, like the old setup
        -- Enter accepts ONLY when the menu is open; otherwise falls through to
        -- nuclear's global insert <CR> = <C-g>u<CR> (newline + undo point).
        ["<CR>"] = { "accept", "fallback" },
        ["<C-y>"] = { "select_and_accept", "fallback" }, -- explicit accept super-tab drops
      },
      appearance = { nerd_font_variant = "mono" }, -- IoskeleyMono spacing
      completion = {
        documentation = { auto_show = true, auto_show_delay_ms = 200 },
        ghost_text = { enabled = false }, -- no ghost text, by request
        -- preselect OFF so a bare Enter with no active item still makes a newline
        list = { selection = { preselect = false, auto_insert = false } },
      },
      signature = { enabled = true },
      sources = { default = { "lsp", "path", "snippets", "buffer" } },
    },
  },

  -- ── snacks: picker · explorer · lazygit · QoL ─────────────────────────
  -- Snacks.lazygit auto-themes lazygit from the active colorscheme, so
  -- lazygit wears Kanagawa for free. Also claudecode's terminal provider.
  {
    "folke/snacks.nvim",
    lazy = false,
    priority = 800,
    opts = {
      bigfile = { enabled = true },
      input = { enabled = true },
      notifier = { enabled = true },
      explorer = { enabled = true },
      dashboard = { enabled = false }, -- no startup screen: low-distraction machine
      lazygit = {}, -- on-demand; configure=true (default) generates the Kanagawa theme
      -- snacks maps TYPED chars (no layout translation), so the physical inverted-T
      -- (i/j/k/l) types u/a/e/o on Halmak and hits nothing. Rebind those typed chars
      -- to the cross so muscle memory holds inside pickers. (Real arrows + Space-NAV
      -- already work; this is the no-modifier letter layer.)  physical->typed:
      --   i->u (up) · k->e (down) · j->a (left) · l->o (right)
      picker = {
        enabled = true,
        win = {
          input = {
            keys = {
              ["<Esc>"] = { "close", mode = { "n", "i" } }, -- one-press close
              ["u"] = { "list_up", mode = "n" }, -- physical i
              ["e"] = { "list_down", mode = "n" }, -- physical k
              ["o"] = { "focus_list", mode = "n" }, -- physical l: into results
            },
          },
          list = {
            keys = {
              ["u"] = "list_up", -- physical i
              ["e"] = "list_down", -- physical k
              ["a"] = "focus_input", -- physical j: back to query box
              ["o"] = "confirm", -- physical l: open
              ["<Esc>"] = "close",
            },
          },
        },
        sources = {
          explorer = {
            win = {
              list = {
                keys = {
                  ["u"] = "list_up", -- physical i
                  ["e"] = "list_down", -- physical k
                  ["a"] = "explorer_close", -- physical j: collapse / shallower
                  ["o"] = "confirm", -- physical l: open file / expand dir
                  ["<Esc>"] = "close",
                  -- file ops on typed chars that don't collide with the cross:
                  ["n"] = "explorer_add", -- typed n (physical b) = New
                  ["x"] = "explorer_del", -- typed x (physical ,) = delete
                },
              },
            },
          },
        },
      },
    },
  },

  -- ── Claude Code (the real IDE protocol, not a terminal wrapper) ───────
  -- Pure-Lua WebSocket server speaking the same MCP protocol as the official
  -- VS Code extension: in-editor diff review, live selection context, file
  -- at-mentions, LSP diagnostics access. Tracks main (the v0.3.0 tag is far
  -- behind). In a diff: accept with :w, reject with :q — which means
  -- nuclear's <C-s>/<C-q> CUA binds double as accept/reject.
  {
    "coder/claudecode.nvim",
    dependencies = { "folke/snacks.nvim" },
    -- no `keys` table => the plugin registers zero keymaps; ours live in lua/keymaps.lua
    cmd = {
      "ClaudeCode", "ClaudeCodeOpen", "ClaudeCodeClose", "ClaudeCodeFocus",
      "ClaudeCodeSelectModel", "ClaudeCodeAdd", "ClaudeCodeSend",
      "ClaudeCodeSendText", "ClaudeCodeTreeAdd", "ClaudeCodeStatus",
      "ClaudeCodeStart", "ClaudeCodeStop", "ClaudeCodeDiffAccept",
      "ClaudeCodeDiffDeny", "ClaudeCodeCloseAllDiffs",
    },
    opts = {
      auto_start = true,
      track_selection = true, -- stream selection changes to Claude in real time
      terminal = {
        provider = "auto", -- snacks
        split_side = "right",
        split_width_percentage = 0.33,
        auto_close = true,
        -- prefer Claude in its own foot window on niri instead? swap to:
        -- provider = "external",
        -- provider_opts = { external_terminal_cmd = "foot -e %s" },
      },
      diff_opts = {
        layout = "vertical",
        keep_terminal_focus = false,
        auto_resize_terminal = true,
      },
    },
  },

  -- ── git ───────────────────────────────────────────────────────────────
  { "lewis6991/gitsigns.nvim", event = { "BufReadPre", "BufNewFile" }, opts = {} },

  -- ── statusline ────────────────────────────────────────────────────────
  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    opts = {
      options = {
        theme = "auto", -- resolves to kanagawa's bundled lualine theme
        globalstatus = true,
        section_separators = "",
        component_separators = "│",
      },
      sections = {
        lualine_a = { "mode" },
        lualine_b = { "branch", "diff" },
        lualine_c = { { "filename", path = 1 } },
        lualine_x = { "diagnostics", "filetype" },
        lualine_y = { "progress" },
        lualine_z = { "location" },
      },
    },
  },

  -- ── icons: nerd glyphs, same nf-* ranges as the rice's icon catalogue ─
  {
    "echasnovski/mini.icons",
    lazy = true,
    opts = {},
    init = function()
      package.preload["nvim-web-devicons"] = function()
        require("mini.icons").mock_nvim_web_devicons()
        return package.loaded["nvim-web-devicons"]
      end
    end,
  },

  -- ── discoverability: live cheat-sheet for nuclear's desc'd mappings ───
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "helix",
      spec = {
        { "<leader>a", group = "claude" },
        { "<leader>c", group = "code" },
        { "<leader>g", group = "git" },
      },
    },
  },

  -- ── motion: installed for nuclear's "Flash" key design; no binds here ──
  -- nuclear-option's README reserves Flash/Flash-back keys; wire them there
  -- via require("flash").jump() / .jump({ search = { forward = false } }).
  {
    "folke/flash.nvim",
    lazy = true, -- loads on first require() from nuclear-option
    opts = {
      modes = {
        search = { enabled = false }, -- don't take over / searches
        char = { enabled = false }, -- don't take over f/t — nuclear owns letters
      },
    },
  },

  -- ── markdown rendering (READMEs, notes) ───────────────────────────────
  { "MeanderingProgrammer/render-markdown.nvim", ft = "markdown", opts = {} },
}
