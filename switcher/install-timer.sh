#!/usr/bin/env bash
# Install (or remove) the systemd user timer that runs "asimov-bg tick" every morning.
# usage: install-timer.sh [--time HH:MM] [--dry-run] | --uninstall
set -euo pipefail

TIME=07:00
DRY=0
UNINSTALL=0
while (($#)); do
  case $1 in
    --time) TIME=${2:?--time needs HH:MM}; shift 2 ;;
    --dry-run) DRY=1; shift ;;
    --uninstall) UNINSTALL=1; shift ;;
    *) echo "usage: $0 [--time HH:MM] [--dry-run] | --uninstall" >&2; exit 1 ;;
  esac
done
[[ $TIME =~ ^([01][0-9]|2[0-3]):[0-5][0-9]$ ]] || { echo "bad time: $TIME (want HH:MM)" >&2; exit 1; }

BIN=$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/asimov-bg
UNIT_DIR=${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user
SYSTEMCTL=${ASIMOV_SYSTEMCTL:-systemctl}

if ((UNINSTALL)); then
  "$SYSTEMCTL" --user disable --now omarchy-asimov-bg.timer || true
  rm -f "$UNIT_DIR/omarchy-asimov-bg.timer" "$UNIT_DIR/omarchy-asimov-bg.service"
  "$SYSTEMCTL" --user daemon-reload
  exit 0
fi

service="[Unit]
Description=Show the next Asimov passage as the desktop background
After=graphical-session.target

[Service]
Type=oneshot
Environment=OMARCHY_PATH=/usr/share/omarchy
Environment=PATH=/usr/share/omarchy/bin:/usr/local/bin:/usr/bin
ExecStart=$BIN tick"
timer="[Unit]
Description=Advance the Asimov background each morning

[Timer]
OnCalendar=*-*-* $TIME:00
Persistent=true
Unit=omarchy-asimov-bg.service

[Install]
WantedBy=timers.target"

if ((DRY)); then
  printf '# %s/omarchy-asimov-bg.service\n%s\n\n# %s/omarchy-asimov-bg.timer\n%s\n' "$UNIT_DIR" "$service" "$UNIT_DIR" "$timer"
  exit 0
fi
mkdir -p "$UNIT_DIR"
printf '%s\n' "$service" >"$UNIT_DIR/omarchy-asimov-bg.service"
printf '%s\n' "$timer" >"$UNIT_DIR/omarchy-asimov-bg.timer"
"$SYSTEMCTL" --user daemon-reload
"$SYSTEMCTL" --user enable --now omarchy-asimov-bg.timer
echo "timer installed: every day at $TIME"
