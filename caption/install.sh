#!/usr/bin/env bash
# Install (or remove) the Asimov caption plugin: a dim passage title on the desktop background.
# usage: caption/install.sh [--keybind] [--dry-run] | --uninstall [--dry-run]
#   --keybind   also add SUPER + ALT + I to ~/.config/hypr/bindings.lua ("asimov-bg now": name the passage in a notification)
# Needs no sudo and no new packages. Every change is logged to ~/.local/state/omarchy-asimov/install-changes.log.
set -euo pipefail

ID=asimov.caption
KEYBIND=0 DRY=0 UNINSTALL=0
while (($#)); do
  case $1 in
    --keybind) KEYBIND=1 ;;
    --dry-run) DRY=1 ;;
    --uninstall) UNINSTALL=1 ;;
    *) echo "usage: $0 [--keybind] [--dry-run] | --uninstall [--dry-run]" >&2; exit 1 ;;
  esac
  shift
done

HERE=$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")
THEME=${ASIMOV_THEME_DIR:-$HOME/.config/omarchy/themes/theme-asimov}   # what "omarchy theme update" refreshes
[[ -f $THEME/caption/manifest.json ]] || THEME=$(dirname "$HERE")
PLUGIN=${ASIMOV_PLUGINS_DIR:-$HOME/.config/omarchy/plugins}/$ID
BINDINGS=${ASIMOV_BINDINGS:-$HOME/.config/hypr/bindings.lua}
STATE_DIR=${ASIMOV_STATE_DIR:-${XDG_STATE_HOME:-$HOME/.local/state}/omarchy-asimov}
OMARCHY=${ASIMOV_OMARCHY:-omarchy}
OMARCHY_SHELL=${ASIMOV_OMARCHY_SHELL:-omarchy-shell}
BIN=$HOME/.local/bin/asimov-bg
[[ -x $BIN ]] || BIN=$(dirname "$HERE")/switcher/asimov-bg
BEGIN='-- asimov-caption begin'
END='-- asimov-caption end'

log() { mkdir -p "$STATE_DIR"; printf '%s %s\n' "$(date -Is)" "$*" >>"$STATE_DIR/install-changes.log"; }
run() { # run DESCRIPTION CMD...: print, then do it unless --dry-run, and log it
  local d=$1; shift
  if ((DRY)); then echo "would: $d"; return 0; fi
  "$@"
  echo "$d"
  log "$d"
}
drop_bindings_block() { sed -i "/^$BEGIN\$/,/^$END\$/d" "$BINDINGS"; }
add_bindings_block() {
  printf '\n%s\no.bind("SUPER + ALT + I", "Show the Asimov passage", "%s now")\n%s\n' "$BEGIN" "$BIN" "$END" >>"$BINDINGS"
}

if ((UNINSTALL)); then
  run "disabled plugin $ID ($OMARCHY plugin disable)" "$OMARCHY" plugin disable "$ID" || true
  if [[ -L $PLUGIN ]]; then run "removed symlink $PLUGIN" rm "$PLUGIN"; fi
  if [[ -f $BINDINGS ]] && grep -q "^$BEGIN\$" "$BINDINGS"; then run "removed the asimov-caption block from $BINDINGS" drop_bindings_block; fi
  exit 0
fi

"$OMARCHY" plugin validate "$THEME/caption" >/dev/null
if [[ -e $PLUGIN && ! -L $PLUGIN ]]; then echo "$PLUGIN exists and is not a symlink; not touching it" >&2; exit 1; fi
run "linked $PLUGIN -> $THEME/caption" bash -c 'mkdir -p "$(dirname "$1")" && ln -sfn "$2" "$1"' _ "$PLUGIN" "$THEME/caption"
run "rescanned plugins ($OMARCHY_SHELL shell rescanPlugins), so the shell sees the new folder" "$OMARCHY_SHELL" shell rescanPlugins
run "enabled plugin $ID ($OMARCHY plugin enable; adds it to ~/.config/omarchy/shell.json plugins[])" "$OMARCHY" plugin enable "$ID"
if ((KEYBIND)); then
  [[ -f $BINDINGS ]] || { echo "no $BINDINGS" >&2; exit 1; }
  if ! grep -q "^$BEGIN\$" "$BINDINGS"; then run "added SUPER + ALT + I to $BINDINGS (asimov-bg now)" add_bindings_block; fi
fi
