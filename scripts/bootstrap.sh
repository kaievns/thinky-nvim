#!/usr/bin/env bash
#
# bootstrap.sh — install + provision the thinky-nvim setup on a booted Arch box.
# Idempotent; safe to re-run. Run as root:  sudo ./scripts/bootstrap.sh
#
#   1. packages    — CLI deps + LSP servers (pacman), fish-lsp (AUR, optional)
#   2. deploy      — config/nvim -> ~kai/.config/nvim
#   3. plugins     — headless lazy.nvim restore to the committed lockfile
#   4. treesitter  — headless parser install (the list lives in plugins.lua)
#
# Assumes a recently `pacman -Syu`'d box (pacman fails on stale DBs because Arch
# mirrors purge old package versions — refresh-then-upgrade yourself; this script
# won't -Syu behind your back). The AUR phase needs kai to sudo without a password
# (or an interactive TTY), same as the other thinky bootstraps.
#
# Expects the nuclear-option.nvim sibling repo at ~kai/projects/ (lazy.nvim
# falls back to cloning github:kaievns/nuclear-option.nvim if it's absent).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
# The whole repo is kai-specific (deploy.sh hardcodes the same) — deliberately
# NOT ${SUDO_USER}: from a root login that would resolve to root.
KAI="kai"
KAI_HOME="$(getent passwd "$KAI" | cut -d: -f6)"

log()   { printf '\033[1;34m::\033[0m %s\n' "$*"; }
phase() { printf '\n\033[1;32m==>\033[0m \033[1m%s\033[0m\n' "$*"; }
die()   { printf '\033[1;31m!!\033[0m %s\n' "$*" >&2; exit 1; }
pkglist() { grep -vE '^[[:space:]]*(#|$)' "$1" || true; }

[[ $EUID -eq 0 ]] || die "run as root (sudo ./scripts/bootstrap.sh)"
[[ -n "$KAI_HOME" && -d "$KAI_HOME" ]] || die "user '$KAI' or their home not found"

# headless nvim exits 0 even when a +command fails, so every nvim phase wraps
# its work in pcall + cquit to get a real exit code
nvim_as_kai() { # $1: lua chunk
  sudo -u "$KAI" -H nvim --headless \
    "+lua local ok, err = pcall(function() $1 end) if ok then vim.cmd('qa') else io.stderr:write(tostring(err) .. '\n') vim.cmd('cquit 1') end"
}

# -----------------------------------------------------------------------------
phase "1/4  Packages"
mapfile -t PKGS < <(pkglist "$REPO_ROOT/packages/pacman.txt")
[[ ${#PKGS[@]} -gt 0 ]] || die "no packages parsed from packages/pacman.txt"
pacman -S --needed --noconfirm "${PKGS[@]}" \
  || die "pacman failed — stale package DBs? run 'pacman -Syu' first, then re-run"

if command -v paru &>/dev/null; then
  mapfile -t AUR < <(pkglist "$REPO_ROOT/packages/aur.txt")
  if [[ ${#AUR[@]} -gt 0 ]]; then
    sudo -u "$KAI" paru -S --needed --noconfirm "${AUR[@]}" \
      || log "AUR build failed — fish-lsp is optional, continuing"
  fi
else
  log "paru not found — skipping AUR packages (fish-lsp); fish files just won't get LSP"
fi

# -----------------------------------------------------------------------------
phase "2/4  Deploy config"
"$SCRIPT_DIR/deploy.sh"

if [[ ! -d "$KAI_HOME/projects/nuclear-option.nvim" ]]; then
  log "NOTE: ~kai/projects/nuclear-option.nvim not found — lazy.nvim will fall"
  log "      back to cloning github:kaievns/nuclear-option.nvim on first launch."
fi

# -----------------------------------------------------------------------------
phase "3/4  Plugins (headless lazy restore — needs network)"
nvim_as_kai "vim.cmd('Lazy! restore')" \
  || die "headless plugin sync failed — run 'nvim' as $KAI and check :Lazy"
[[ -d "$KAI_HOME/.local/share/nvim/lazy/nvim-treesitter" ]] \
  || die "plugin sync incomplete (nvim-treesitter missing under ~/.local/share/nvim/lazy)"

# -----------------------------------------------------------------------------
phase "4/4  Treesitter parsers (headless)"
nvim_as_kai "require('nvim-treesitter').install(vim.g.thinky_ts_parsers):wait(600000)" \
  || log "parser install incomplete — they retry via :TSUpdate / the lazy build hook"

# -----------------------------------------------------------------------------
phase "Done"
echo "thinky-nvim installed. Sanity checks:"
echo "  • nvim '+checkhealth claudecode'   (CLI found, IDE server up)"
echo "  • nvim '+checkhealth vim.lsp'      (servers attach per filetype)"
echo "  • in nvim: <Space>aa toggles Claude; in a Claude diff :w accepts, :q rejects"
