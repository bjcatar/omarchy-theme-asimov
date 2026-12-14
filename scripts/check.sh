#!/usr/bin/env bash
# Check this repo against what "omarchy theme install" accepts on Omarchy 4.6.x.
# Rules come from /usr/share/omarchy/bin/omarchy-theme-set and omarchy-theme-install.
# usage: scripts/check.sh   (needs python3 with Pillow for the image sizes)
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
fail=0
bad() { echo "FAIL $*"; fail=1; }
ok() { echo "ok   $*"; }

# 1. installed name: basename, minus .git, minus a leading omarchy-, minus a trailing -theme, lowercased
name=$(basename -- "${1:-$(git config --get remote.origin.url 2>/dev/null || echo omarchy-theme-asimov)}" .git | sed -E 's/^omarchy-//; s/-theme$//' | tr '[:upper:]' '[:lower:]')
[[ $name =~ ^[a-z0-9_][a-z0-9._+-]*$ ]] && ok "installs as theme '$name'" || bad "unusable theme name '$name'"

# 2. files the installer drops from a git theme (is_denied_installed_file), and symlinks, which are skipped
for f in *; do
  case $f in
    *.lua | alacritty.toml | foot.ini | ghostty.conf | kitty.conf | vscode.json) bad "$f is dropped by omarchy-theme-set" ;;
  esac
  [[ -L $f ]] && bad "$f is a symlink; omarchy-theme-set skips it"
done
[[ -z $(find . -path ./.git -prune -o -type l -print) ]] && ok "no symlinks" || bad "symlinks found"
[[ -z $(find . -path ./.git -prune -o -name '*.lua' -print) ]] && ok "no .lua files" || bad ".lua files present"

# 3. colors.toml: mode plus the 25 semantic colors plus the two splash colors, all #rrggbb
keys="accent selection muted splash_accent splash_foreground background dark_background darker_background lighter_background foreground dark_foreground light_foreground bright_foreground red yellow orange green cyan blue magenta brown bright_red bright_yellow bright_green bright_cyan bright_blue bright_magenta"
grep -q '^mode = "dark"$' colors.toml && ok "mode = dark" || bad "mode missing or not dark"
for k in $keys; do grep -Eq "^$k = \"#[0-9a-f]{6}\"$" colors.toml || bad "colors.toml: $k missing or not #rrggbb"; done
[[ $(grep -c ' = "#' colors.toml) -eq 27 ]] && ok "27 colors" || bad "expected 27 colors"

# 4. small files
[[ $(cat icons.theme) =~ ^Yaru-[a-z]+$ ]] && ok "icons.theme" || bad "icons.theme"
[[ $(cat keyboard.rgb) =~ ^[0-9a-f]{6}$ ]] && ok "keyboard.rgb" || bad "keyboard.rgb"
[[ $(cat chromium.theme) =~ ^[0-9]+,[0-9]+,[0-9]+$ ]] && ok "chromium.theme" || bad "chromium.theme"
[[ -f preview.png ]] && ok "preview.png" || bad "preview.png missing"

# 5. backgrounds: 3840x2160 minimum, NNNN-slug names, one manifest row per file
python3 - <<'PY' || fail=1
import json, os, re, sys
from PIL import Image
m = json.load(open("manifest.json")); files = sorted(os.listdir("backgrounds")); bad = 0
if [r["file"] for r in m] != files: print("FAIL manifest.json files differ from backgrounds/:", [r["file"] for r in m], files); bad = 1
for r in m:
    if not re.fullmatch(r"\d{4}-[a-z0-9-]+\.(webp|png|jpg)", r["file"]) or not r["file"].startswith(r["number"] + "-"): print("FAIL bad name", r["file"]); bad = 1
    if not all(r.get(k) for k in ("number", "file", "passage", "book", "chapter")): print("FAIL empty field", r); bad = 1
    w, h = Image.open("backgrounds/" + r["file"]).size
    if w < 3840 or h < 2160: print("FAIL", r["file"], "is only", w, "x", h); bad = 1
print("ok   %d backgrounds, all >= 3840x2160, names and manifest agree" % len(m) if not bad else "")
sys.exit(bad)
PY
exit $fail
