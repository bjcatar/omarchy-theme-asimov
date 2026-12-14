# Asimov

![Preview](preview.webp)

A dark Omarchy theme with original 4K backgrounds that follow the story order of Isaac Asimov's Robot, Empire and Foundation series. Each background is one passage, numbered in story order.

> Original artwork inspired by Isaac Asimov's Robot, Empire and Foundation series; not affiliated


## Batch 1

| # | Passage | Book | Chapter |
|---|---|---|---|
| 0001 | Robbie and Gloria in the Park | I, Robot | Robbie |
| 0002 | Speedy Circling the Selenium Pool | I, Robot | Runaround |
| 0003 | The Shrine Cutie Built | I, Robot | Reason |
| 0004 | Dave and His Six Subrobots | I, Robot | Catch That Rabbit |
| 0005 | Herbie Among the Lab Benches | I, Robot | Liar! |

## Batch 2

| # | Passage | Book | Chapter |
|---|---|---|---|
| 0019 | The Express Strips of New York | The Caves of Steel | ch. ~3 |
| 0042 | The Zeroth Decision | Robots and Empire | ch. ~17 |
| 0057 | Streeling at Night | Prelude to Foundation | ch. ~3 |
| 0060 | The Heights of Wye | Prelude to Foundation | ch. ~14 |
| 0061 | The Imperial Gardens at Dusk | Prelude to Foundation | ch. ~18 |
| 0066 | Gaal Dornick Lands on Trantor | Foundation | Part I: The Psychohistorians |
| 0068 | The Encyclopedists' Hall on Terminus | Foundation | Part II: The Encyclopedists |
| 0069 | The Vault of Hari Seldon | Foundation | Part II: The Encyclopedists |
| 0074 | Mallow's Trading Ship Over Korell | Foundation | Part IV: The Traders |
| 0077 | Bel Riose on the Imperial Bridge | Foundation and Empire | Part I: The General |
| 0081 | Kalgan's Cold Palace | Foundation and Empire | Part II: The Mule |
| 0089 | The Radiant of the Second Foundation | Second Foundation | Part II: Search by the Foundation |
| 0093 | The Far Star Leaves Terminus | Foundation's Edge | ch. ~10 |
| 0094 | The Pastoral Fields of Gaia | Foundation's Edge | ch. ~14 |
| 0103 | Earth, Glowing Gray | Foundation and Earth | Part VII: Earth |

The full list is in [`manifest.json`](manifest.json) (number, file, passage, book, chapter). The background file names carry the passage name, so `omarchy theme bg current` prints it.

## Install

```sh
omarchy theme install https://github.com/bjcatar/omarchy-theme-asimov
```

This installs it as the theme `theme-asimov`. Use `omarchy theme bg next` to step through the backgrounds, or the [switcher](switcher/README.md) for fixed, random and story-order modes with a morning timer.

To update later, run `~/.config/omarchy/themes/theme-asimov/scripts/update.sh`. It pulls the theme and refreshes the copy Omarchy's background picker reads (`omarchy theme update` alone leaves that copy stale). It needs no sudo.

## Caption

An optional Omarchy shell plugin that shows the passage name in a bottom corner of the desktop, dim and click-through, for example "Speedy Circling the Selenium Pool · I, Robot". It sits on the Bottom layer, above the wallpaper and below windows, so it only shows when the desktop is visible. Nothing is drawn into the images. It follows the live background, so it works with the switcher, `omarchy theme bg next` and the picker.

```sh
~/.config/omarchy/themes/theme-asimov/caption/install.sh --keybind   # --uninstall to remove
```

It needs no packages and no sudo. `--keybind` adds SUPER + ALT + I, which runs `asimov-bg now` to name the passage in a notification.

## Palette

`colors.toml` is pulled from the batch art: the amber of the lit scenes for the accent, the blue-black of the shadows for the backgrounds, and warm off-white for the text. `icons.theme` is `Yaru-yellow`, `keyboard.rgb` is the accent, and `chromium.theme` is the desktop background colour.

## Artwork

The images are original AI-assisted artwork, made for this theme. They are 3840x2160 WebP (quality 88), upscaled from 1280x720 originals with SwinIR-L.

## Licence

The MIT licence in [LICENSE](LICENSE) covers the theme configuration and the switcher code.
