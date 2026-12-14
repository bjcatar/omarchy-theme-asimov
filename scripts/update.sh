#!/usr/bin/env bash
# Update the installed Asimov theme and refresh Omarchy's picker copy of it.
# "omarchy theme update" only runs git pull; the picker and "omarchy theme bg next" read
# ~/.local/state/omarchy/current/theme, a copy that only "omarchy theme set" rebuilds, so new
# backgrounds stayed invisible there. This copies just backgrounds/ and manifest.json into it:
# no retint, no pkexec, and the wallpaper on screen is not touched. Only new or newer files are copied, so
# the file on screen is never rewritten.
# usage: scripts/update.sh [--refresh-only]
set -euo pipefail

STATE=${ASIMOV_OMARCHY_STATE:-$HOME/.local/state/omarchy}
THEME=${ASIMOV_THEME_DIR:-$HOME/.config/omarchy/themes/theme-asimov}

if [[ ${1:-} != --refresh-only ]]; then git -C "$THEME" pull --ff-only; fi

if [[ $(cat "$STATE/current/theme.name" 2>/dev/null) != theme-asimov ]]; then
  echo "theme-asimov is not the current theme; nothing to refresh"
  exit 0
fi
mkdir -p "$STATE/current/theme/backgrounds"
for f in "$STATE/current/theme/backgrounds/"*; do
  if [[ -e $f && ! -e $THEME/backgrounds/$(basename -- "$f") ]]; then rm -f -- "$f"; fi
done
cp -au "$THEME/backgrounds/." "$STATE/current/theme/backgrounds/"
cp -f "$THEME/manifest.json" "$STATE/current/theme/manifest.json"
echo "refreshed the picker copy: $(find "$STATE/current/theme/backgrounds" -maxdepth 1 -type f | wc -l) backgrounds"
