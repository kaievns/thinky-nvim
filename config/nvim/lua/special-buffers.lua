-- special-buffers.lua — re-arm the built-in read-only buffers after nuclear.
--
-- nuclear-option.nvim nukes every printable char (32..126, minus ':' and
-- digits) to <Nop>/<C-x>/<A-x> in n/v/x and then remaps them GLOBALLY. Plugins
-- that set their OWN buffer-local maps survive (buffer-local beats global), but
-- the built-in special buffers — quickfix/location-list (0 buffer-local maps),
-- help (4), man (5) — do not set the action keys buffer-locally, so nuclear's
-- global remaps shadow their defaults:
--
--   verified on the laptop (typed Halmak chars after kanata; ft=qf/help/man):
--     <CR> -> "o"      (open-line — was: jump-to-entry / follow-tag / -)
--     q    -> smart_home  (was: close the window)         [physical "Record" cell]
--     o    -> "l"      (right — was: open in split)
--     Tab  -> ">>"     (indent — was: next help link)
--     i/k  -> <C-d>zz / "n" (scroll/search — wrong inside a list)
--
-- This module restores the EXPECTED actions as BUFFER-LOCAL maps (which win over
-- nuclear's globals) while staying coherent with the inverted-T spatial model:
--   • lhs are PHYSICAL QWERTY positions, translated through nuclear's own halmak
--     layout — so every key lands under the finger the grid puts it on, exactly
--     like the rest of the config (layout-agnostic, no Halmak literals here).
--   • Enter            = the primary action (jump / follow / open).
--   • inverted-T i/j/k/l = up / left / down / right within the list.
--   • physical q       = CLOSE. "q closes" is the universal special-buffer idiom,
--                        and the Record-macro cell is meaningless in a read-only
--                        buffer. (<C-q>=quit already works globally; Esc is the
--                        system-wide Caps-tap, left for the picker/float layer.)
--   • real arrows + Space-NAV already navigate (nuclear maps <Up>->k etc.), so
--     navigation is double-covered; these letter maps fix the *letters* too.

local M = {}

-- Reuse nuclear's layout engine so a physical position resolves to the same
-- typed key nuclear bound globally. Degrades to identity if nuclear is absent
-- (e.g. plain QWERTY without the plugin) — then physical == typed anyway.
local function physical_translator()
  -- Prefer the LIVE layout nuclear was configured with, so this tracks whatever
  -- opts/layout the plugin got (no hardcoded "halmak" drift).
  local ok, nuclear = pcall(require, "nuclear_option")
  if ok and nuclear.layout and nuclear.layout.from_qwerty then
    return nuclear.layout.from_qwerty
  end
  -- Fallbacks: load halmak directly, else identity (plain QWERTY w/o the plugin).
  local ok2, layouts = pcall(require, "nuclear_option.util.layout")
  if not ok2 then
    return function(k) return k end
  end
  return layouts.load("halmak", { convert_ctrls = false, convert_alts = false }).from_qwerty
end

local from_qwerty = physical_translator()

-- Set a buffer-local normal-mode map whose lhs is given as a PHYSICAL position.
-- rhs may be a string (feedkeys-style) or a function. Always silent + nowait
-- (nowait stops a multi-key global/plugin map from delaying a single keypress).
local function pmap(buf, physical_lhs, rhs, desc)
  vim.keymap.set("n", from_qwerty(physical_lhs), rhs, {
    buffer = buf,
    silent = true,
    nowait = true,
    desc = desc,
  })
end

-- The shared cross + close, applied to every read-only list/doc buffer so the
-- spatial model holds identically everywhere. `close` is per-buffer because the
-- right "close this thing" command differs (cclose vs helpclose vs man's q).
-- Note: physical o (End cell) is deliberately NOT bound here — qf/help repurpose
-- it as "open in split", and End-of-line is meaningless in a list. p/; keep the
-- inverted-T pinky column as PgUp/PgDn, which IS useful for scrolling docs.
local function arm_common(buf, close_rhs)
  -- inverted-T navigation (letters; real arrows + Space-NAV already work too)
  pmap(buf, "i", "k", "Up")
  pmap(buf, "k", "j", "Down")
  pmap(buf, "j", "h", "Left")
  pmap(buf, "l", "l", "Right")
  pmap(buf, "p", "<C-u>", "Page up")         -- physical p = PgUp cell
  pmap(buf, ";", "<C-d>", "Page down")       -- physical ; = PgDn cell
  -- close — physical q ("Record" cell): universal special-buffer close
  pmap(buf, "q", close_rhs, "Close")
end

-- ── quickfix / location list ────────────────────────────────────────────────
-- buftype=quickfix, ft=qf. ZERO buffer-local maps under nuclear → fully broken.
-- Enter must jump to the entry; o opens & keeps focus in the list; close=cclose
-- (works for both quickfix and location lists — :q on the qf window also fine).
function M.qf(buf)
  arm_common(buf, "<cmd>cclose<CR>")
  pmap(buf, "<CR>", "<CR>", "Jump to entry")                 -- default qf <CR>=jump
  -- physical o = "open entry, stay in the quickfix window" (vim's native o-ish):
  pmap(buf, "o", "<CR><C-w>p", "Open entry, keep list focus")
end

-- ── help ────────────────────────────────────────────────────────────────────
-- buftype=help, ft=help. Only [[ ]] g== gO survive. Restore tag-follow + close.
function M.help(buf)
  arm_common(buf, "<cmd>helpclose<CR>")
  pmap(buf, "<CR>", "<C-]>", "Follow help tag")              -- default help <CR>
  pmap(buf, "t", "<C-t>", "Jump back (help tag stack)")      -- physical t = Jump< cell
  pmap(buf, "o", "<C-w>v<C-]>", "Follow tag in vertical split")
end

-- ── man ─────────────────────────────────────────────────────────────────────
-- ft=man already keeps buffer-local q (close) and j/k (gj/gk). What nuclear
-- still breaks: K (open man page for word — globally remapped to N) and <CR>.
-- We re-arm the full cross for coherence and restore K/<CR> to follow links.
function M.man(buf)
  arm_common(buf, "<cmd>lclose<CR><C-w>q")                   -- mirrors man.lua's own q
  -- follow the reference under cursor (man.lua exposes this via K / <C-]>):
  pmap(buf, "<CR>", "<cmd>Man<CR>", "Open man page under cursor")
  pmap(buf, "y", "<cmd>Man<CR>", "Open man page under cursor")  -- physical y = Hover cell
end

-- ── netrw ───────────────────────────────────────────────────────────────────
-- netrw sets ~94 buffer-local maps, ALL of which beat nuclear, so it is NOT
-- broken — but its letter geometry fights the inverted-T (e.g. i=cycle style,
-- s=sort, o/v/t=split-open). It is only reachable as a FALLBACK (snacks.explorer
-- is the real browser). We make a *minimal* coherence pass: keep netrw's own
-- <CR>/-/o/v/t (don't fight a working UI), only ensure the inverted-T letters
-- and a close key behave, since those are the muscle-memory ones. We deliberately
-- do NOT remap netrw's mark/sort verbs.
function M.netrw(buf)
  -- netrw's <CR> already opens; '-' goes up. Add the cross + close without
  -- clobbering netrw's split-open verbs (o/v/t/p stay netrw's).
  pmap(buf, "i", "k", "Up")
  pmap(buf, "k", "j", "Down")
  pmap(buf, "j", "<Plug>NetrwBrowseUpDir", "Up a directory")  -- left = ascend, matches "-"
  pmap(buf, "l", "<CR>", "Enter dir / open file")             -- right = descend/open
  pmap(buf, "q", "<cmd>bdelete<CR>", "Close explorer")
end

-- ── snacks / lazygit TERMINAL ───────────────────────────────────────────────
-- buftype=terminal. nuclear's GLOBAL terminal-mode maps are now:
--   <C-j> <C-k> <C-l> = pane left/down/right,  <C-S-i> = pane up,  <C-t> = toggle.
-- Tab (<C-i>) is NO LONGER taken by nuclear (fixed in mappings/system.lua), so
-- it passes through to any TUI — Claude and lazygit get Tab for free everywhere.
-- The only remaining courtesy: in lazygit, hand <C-j/k/l> to the TUI (they're
-- lazygit's own) instead of letting nuclear's pane motion eat them. A plain
-- shell keeps nuclear's pane maps (useful there).
function M.term(buf)
  -- lazygit terminals are launched via Snacks.lazygit; the job's buffer name
  -- contains "lazygit" (e.g. "term://…//…:lazygit"). That's the reliable signal.
  local name = vim.api.nvim_buf_get_name(buf):lower()
  if name:match("lazygit") then
    for _, c in ipairs({ "<C-j>", "<C-k>", "<C-l>" }) do
      vim.keymap.set("t", c, c, {
        buffer = buf, silent = true, desc = "Pass-through to lazygit",
      })
    end
    -- <C-t> (toggle Claude) stays as the deliberate escape; nothing to undo.
  end
end

-- ── wire-up ─────────────────────────────────────────────────────────────────
function M.setup()
  local grp = vim.api.nvim_create_augroup("thinky-special-buffers", { clear = true })

  vim.api.nvim_create_autocmd("FileType", {
    group = grp,
    pattern = { "qf", "help", "man", "netrw" },
    callback = function(ev)
      local ft = ev.match
      if ft == "qf" then M.qf(ev.buf)
      elseif ft == "help" then M.help(ev.buf)
      elseif ft == "man" then M.man(ev.buf)
      elseif ft == "netrw" then M.netrw(ev.buf)
      end
    end,
  })

  vim.api.nvim_create_autocmd("TermOpen", {
    group = grp,
    callback = function(ev) M.term(ev.buf) end,
  })
end

return M
