#!/usr/bin/env bash
#
# deploy.sh — push this repo's nvim config onto the running system.
#   config/nvim/... -> /home/kai/.config/nvim   (kai:kai)
# This repo OWNS ~/.config/nvim: the target is replaced wholesale (no stale
# files), with a one-time backup if something unrecognized already lives there.
# Plugins/data (~/.local/share/nvim, ~/.local/state/nvim) are never touched.
#
# Run as root:  sudo ./scripts/deploy.sh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
KAI="kai"
KAI_HOME="$(getent passwd "$KAI" | cut -d: -f6)"
DEST="$KAI_HOME/.config/nvim"

log() { printf '\033[1;34m::\033[0m %s\n' "$*"; }
[[ $EUID -eq 0 ]] || { echo "run as root (sudo ./scripts/deploy.sh)" >&2; exit 1; }
[[ -n "$KAI_HOME" && -d "$KAI_HOME" ]] || { echo "user '$KAI' or their home missing" >&2; exit 1; }

# back up an existing config that isn't ours (ours carries the thinky-nvim header)
if [[ -e "$DEST" ]] && ! grep -q "thinky-nvim" "$DEST/init.lua" 2>/dev/null; then
  BAK="$DEST.bak.$(date +%s)"
  mv "$DEST" "$BAK"
  log "existing non-thinky-nvim config moved to $BAK"
fi

log "config/nvim -> $DEST"
rm -rf "$DEST"
install -d -o "$KAI" -g "$KAI" "$KAI_HOME/.config"
cp -r --preserve=mode,timestamps "$REPO_ROOT/config/nvim" "$DEST"
chown -R "$KAI:$KAI" "$DEST"

log "deploy complete — plugins sync on next launch (or: sudo -u $KAI -H nvim --headless '+Lazy! restore' +qa)"
