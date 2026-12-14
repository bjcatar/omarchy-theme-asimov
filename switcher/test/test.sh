#!/usr/bin/env bash
# Dry-run tests for asimov-bg: fake backgrounds, stubbed omarchy-theme-bg-set and notify-send.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
BIN=$HERE/../asimov-bg
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
mkdir -p "$T/bg" "$T/bin"
cat >"$T/manifest.json" <<'JSON'
[
 {"number":"0001","file":"0001-a.webp","passage":"Passage A","book":"Book One","chapter":"Ch 1"},
 {"number":"0002","file":"0002-b.webp","passage":"Passage B","book":"Book One","chapter":"Ch 2"},
 {"number":"0003","file":"0003-c.webp","passage":"Passage C","book":"Book Two","chapter":"Part I"},
 {"number":"0004","file":"0004-d.webp","passage":"Passage D","book":"Book Two","chapter":"Part II"}
]
JSON
for f in 0001-a 0002-b 0003-c 0004-d; do : >"$T/bg/$f.webp"; done
# shellcheck disable=SC2016
printf '#!/bin/sh\necho "$1" >>"%s/set.log"\n' "$T" >"$T/bin/bg-set"
printf '#!/bin/sh\necho "$*" >>"%s/notify.log"\n' "$T" >"$T/bin/notify-send"
chmod +x "$T/bin/"*
export ASIMOV_BG_DIR=$T/bg ASIMOV_MANIFEST=$T/manifest.json ASIMOV_STATE_DIR=$T/state ASIMOV_BG_SET=$T/bin/bg-set PATH=$T/bin:$PATH

fail=0
check() { # check DESCRIPTION EXPECTED ACTUAL
  if [[ $2 == "$3" ]]; then echo "ok   $1"; else echo "FAIL $1: expected '$2' got '$3'"; fail=1; fi
}
last() { basename "$(tail -n1 "$T/set.log")"; }

"$BIN" next >/dev/null;               check "first next starts at 0001" 0001-a.webp "$(last)"
"$BIN" next >/dev/null;               check "next goes to 0002" 0002-b.webp "$(last)"
"$BIN" prev >/dev/null;               check "prev goes back to 0001" 0001-a.webp "$(last)"
"$BIN" prev >/dev/null;               check "prev wraps to 0004" 0004-d.webp "$(last)"
"$BIN" next >/dev/null;               check "next wraps to 0001" 0001-a.webp "$(last)"
"$BIN" jump 3 >/dev/null;             check "jump 3" 0003-c.webp "$(last)"
"$BIN" jump 0002 >/dev/null;          check "jump 0002" 0002-b.webp "$(last)"
check "notification names the passage" "-a Asimov Asimov 0002: Passage B Book One, Ch 2" "$(tail -n1 "$T/notify.log")"
check "jump to unknown number fails" fail "$("$BIN" jump 99 >/dev/null 2>&1 && echo ok || echo fail)"
check "non-number fails" fail "$("$BIN" jump abc >/dev/null 2>&1 && echo ok || echo fail)"

"$BIN" mode story >/dev/null; "$BIN" jump 1 >/dev/null
"$BIN" tick >/dev/null;               check "story tick advances" 0002-b.webp "$(last)"
"$BIN" tick >/dev/null;               check "second tick same day is a no-op" 0002-b.webp "$(last)"
"$BIN" tick --force >/dev/null;       check "tick --force advances" 0003-c.webp "$(last)"

"$BIN" mode fixed 4 >/dev/null;       check "mode fixed 4 shows 0004" 0004-d.webp "$(last)"
n=$(wc -l <"$T/set.log"); "$BIN" tick >/dev/null
check "fixed mode tick changes nothing" "$n" "$(wc -l <"$T/set.log")"

"$BIN" mode random >/dev/null
ok=1; prev=$(last)
for _ in 1 2 3 4 5 6 7 8; do "$BIN" tick >/dev/null; [[ $(last) != "$prev" ]] || ok=0; prev=$(last); done
check "random never repeats the last passage" 1 "$ok"

ln -nsf "$T/bg/0002-b.webp" "$T/link"
check "now names the passage on screen" "-a Asimov Asimov 0002: Passage B Book One, Ch 2" "$(ASIMOV_LINK=$T/link "$BIN" now >/dev/null; tail -n1 "$T/notify.log")"
ln -nsf "$T/elsewhere.png" "$T/link"
check "now fails off-theme" fail "$(ASIMOV_LINK=$T/link "$BIN" now >/dev/null 2>&1 && echo ok || echo fail)"

rm "$T/bg/0003-c.webp"
"$BIN" mode story >/dev/null; "$BIN" jump 2 >/dev/null; "$BIN" next >/dev/null
check "story skips passages with no file" 0004-d.webp "$(last)"
check "list shows 3 passages" 3 "$("$BIN" list | wc -l)"
check "status shows mode" "mode: story" "$("$BIN" status | head -n1)"

# the installed theme wins over the clone the script lives in
mkdir -p "$T/home/.config/omarchy/themes/theme-asimov/backgrounds"
sed 's/Passage A/Installed A/' "$T/manifest.json" >"$T/home/.config/omarchy/themes/theme-asimov/manifest.json"
cp "$T/bg/"*.webp "$T/home/.config/omarchy/themes/theme-asimov/backgrounds/"
check "prefers the installed theme" "0001  Installed A  (Book One, Ch 1)" "$(env -u ASIMOV_BG_DIR -u ASIMOV_MANIFEST HOME="$T/home" "$BIN" list | head -n1)"

# timer installer: dry run output and install/uninstall against a stub systemctl, in a temp config dir
printf '#!/bin/sh\necho "$*" >>"%s/systemctl.log"\n' "$T" >"$T/bin/systemctl"; chmod +x "$T/bin/systemctl"
export XDG_CONFIG_HOME=$T/cfg ASIMOV_SYSTEMCTL=$T/bin/systemctl
check "dry-run shows chosen time" "OnCalendar=*-*-* 06:30:00" "$("$HERE/../install-timer.sh" --time 06:30 --dry-run | grep OnCalendar)"
check "bad time rejected" fail "$("$HERE/../install-timer.sh" --time 25:00 >/dev/null 2>&1 && echo ok || echo fail)"
"$HERE/../install-timer.sh" >/dev/null
check "default time is 07:00" "OnCalendar=*-*-* 07:00:00" "$(grep OnCalendar "$T/cfg/systemd/user/omarchy-asimov-bg.timer")"
check "service runs asimov-bg tick" "asimov-bg tick" "$(grep -o 'asimov-bg tick' "$T/cfg/systemd/user/omarchy-asimov-bg.service")"
"$HERE/../install-timer.sh" --uninstall
check "uninstall removes units" 0 "$(find "$T/cfg" -name 'omarchy-asimov-bg.*' | wc -l)"
# caption installer: stub omarchy, temp plugin dir and bindings file
printf '#!/bin/sh
echo "$*" >>"%s/omarchy.log"
' "$T" >"$T/bin/omarchy"; chmod +x "$T/bin/omarchy"
printf '#!/bin/sh
echo "shell $*" >>"%s/omarchy.log"
' "$T" >"$T/bin/omarchy-shell"; chmod +x "$T/bin/omarchy-shell"
printf '%s
' '-- my bindings' >"$T/bindings.lua"
export ASIMOV_OMARCHY_SHELL=$T/bin/omarchy-shell ASIMOV_OMARCHY=$T/bin/omarchy ASIMOV_PLUGINS_DIR=$T/plugins ASIMOV_BINDINGS=$T/bindings.lua ASIMOV_STATE_DIR=$T/cstate ASIMOV_THEME_DIR=$HERE/../..
CAP=$HERE/../../caption/install.sh
"$CAP" --keybind >/dev/null
check "caption install links the plugin" "$(readlink -f "$HERE/../../caption")" "$(readlink -f "$T/plugins/asimov.caption")"
check "caption install validates, then enables" "plugin validate|shell shell rescanPlugins|plugin enable asimov.caption" "$(sed 's#^plugin validate .*#plugin validate#' "$T/omarchy.log" | paste -sd'|')"
check "caption changes are logged" 4 "$(wc -l <"$T/cstate/install-changes.log")"
check "caption keybind added once" 1 "$("$CAP" --keybind >/dev/null; grep -c 'SUPER + ALT + I' "$T/bindings.lua")"
"$CAP" --uninstall >/dev/null
check "caption uninstall removes link and keybind" "0 0" "$(find "$T/plugins" -name asimov.caption | wc -l) $(grep -c asimov-caption "$T/bindings.lua")"
check "caption uninstall keeps other bindings" "-- my bindings" "$(head -n1 "$T/bindings.lua")"
unset ASIMOV_OMARCHY_SHELL ASIMOV_OMARCHY ASIMOV_PLUGINS_DIR ASIMOV_BINDINGS ASIMOV_STATE_DIR ASIMOV_THEME_DIR
# update.sh: refresh the picker copy only when theme-asimov is the current theme
mkdir -p "$T/omstate/current/theme/backgrounds" "$T/upd/backgrounds"
printf theme-asimov >"$T/omstate/current/theme.name"
: >"$T/omstate/current/theme/backgrounds/stale.webp"; : >"$T/upd/backgrounds/0007-new.webp"; echo '[]' >"$T/upd/manifest.json"
UPD=$HERE/../../scripts/update.sh
export ASIMOV_OMARCHY_STATE=$T/omstate ASIMOV_THEME_DIR=$T/upd
"$UPD" --refresh-only >/dev/null
check "refresh copies new backgrounds and drops stale ones" "0007-new.webp" "$(ls "$T/omstate/current/theme/backgrounds")"
check "refresh copies the manifest" "[]" "$(cat "$T/omstate/current/theme/manifest.json")"
check "refresh succeeds with nothing stale" "refreshed the picker copy: 1 backgrounds" "$("$UPD" --refresh-only)"
printf theme-other >"$T/omstate/current/theme.name"; : >"$T/upd/backgrounds/0008-newer.webp"
"$UPD" --refresh-only >/dev/null
check "refresh leaves another current theme alone" "0007-new.webp" "$(ls "$T/omstate/current/theme/backgrounds")"
unset ASIMOV_OMARCHY_STATE ASIMOV_THEME_DIR
exit $fail
