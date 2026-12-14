#!/usr/bin/env bash
# Prints "number<TAB>passage<TAB>book" each time the desktop background changes to a
# different file; an empty line when that file is not an Asimov passage. Runs until its
# parent (the Omarchy shell) exits. Test hooks: ASIMOV_LINK, ASIMOV_MANIFEST, ASIMOV_POLL.
LINK=${ASIMOV_LINK:-$HOME/.local/state/omarchy/current/background}
MANIFEST=${ASIMOV_MANIFEST:-$HOME/.config/omarchy/themes/theme-asimov/manifest.json}
[[ -f $MANIFEST ]] || MANIFEST=$HOME/.local/state/omarchy/current/theme/manifest.json
POLL=${ASIMOV_POLL:-2}
last=x
while kill -0 "$PPID" 2>/dev/null; do
  cur=$(readlink -f "$LINK" 2>/dev/null)
  if [[ $cur != "$last" ]]; then
    last=$cur
    jq -r --arg f "$(basename -- "$cur")" \
      '[.[] | select(.file == $f)][0] | if . then "\(.number)\t\(.passage)\t\(.book)" else "" end' \
      "$MANIFEST" 2>/dev/null || echo
  fi
  sleep "$POLL"
done
