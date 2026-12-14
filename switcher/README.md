# Asimov background switcher

Picks the desktop background from the theme's passages and shows which passage is on screen. Written against Omarchy 4.6.1: it only calls `omarchy-theme-bg-set` (`omarchy theme bg set`), `jq` and `notify-send`.

Needs the theme installed first (`omarchy theme install https://github.com/bjcatar/omarchy-theme-asimov`, which installs as `theme-asimov`). The script reads `manifest.json` and `backgrounds/` from the installed theme, `~/.config/omarchy/themes/theme-asimov`, so `omarchy theme update` alone brings new passages. If that folder is missing it uses the folder it sits in. `ASIMOV_THEME_DIR` overrides both.

```sh
S=~/.config/omarchy/themes/theme-asimov/switcher   # or ~/Projects/personal/omarchy-theme-asimov/switcher
$S/asimov-bg status                # mode, current passage
$S/asimov-bg list                  # every passage with a file on disk

$S/asimov-bg mode story            # one passage per tick, in story order (default)
$S/asimov-bg mode random           # a different random passage per tick
$S/asimov-bg mode fixed 3          # show passage 0003 and keep it; ticks do nothing

$S/asimov-bg next | prev           # step through story order, wraps around
$S/asimov-bg jump 12               # jump to any passage by number (12 or 0012)
$S/asimov-bg random
```

Every change shows a notification such as `Asimov 0003: The Shrine Cutie Built` with the book and chapter underneath. `omarchy theme bg current` also prints the name, taken from the file name (Title Case, no number).

## Morning timer

```sh
$S/install-timer.sh --dry-run          # print the two unit files, change nothing
$S/install-timer.sh                    # daily at 07:00
$S/install-timer.sh --time 06:30       # another time
$S/install-timer.sh --uninstall
```

It writes `omarchy-asimov-bg.timer` and `.service` to `~/.config/systemd/user/` and enables the timer. The service runs `asimov-bg tick`: story mode advances one passage, random mode picks one, fixed mode does nothing. The timer is `Persistent=true`, so a morning the laptop was off or asleep is caught up on the next wake. Story mode advances at most once per calendar day (`tick --force` overrides).

## State

`~/.local/state/omarchy-asimov/state` holds `mode`, `current` and `advanced`. Delete it to start over at passage 0001.

## Behaviour to know

- Picking another Omarchy theme replaces the background. The next tick puts the next passage back.
- `omarchy theme bg next` and re-selecting the theme cycle backgrounds in file order without telling this script. The next `next` or tick continues from the passage this script last showed.
- With a passage list that grows, new passages appear after `omarchy theme update`; a missing file is skipped.

## Tests

```sh
switcher/test/test.sh      # fake backgrounds, stubbed bg-set / notify-send / systemctl
shellcheck switcher/asimov-bg switcher/install-timer.sh switcher/test/test.sh
```
