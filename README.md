# Asimov

A dark Omarchy theme with original 4K backgrounds that follow the story order of Isaac Asimov's Robot, Empire and Foundation series. Each background is one passage, numbered in story order.

> Original artwork inspired by Isaac Asimov's Robot, Empire and Foundation series; not affiliated

![Preview](preview.png)

## Batch 1

| # | Passage | Book | Chapter |
|---|---|---|---|
| 0001 | Robbie and Gloria in the Park | I, Robot | Robbie |
| 0002 | Speedy Circling the Selenium Pool | I, Robot | Runaround |
| 0003 | The Shrine Cutie Built | I, Robot | Reason |
| 0004 | Dave and His Six Subrobots | I, Robot | Catch That Rabbit |
| 0005 | Herbie Among the Lab Benches | I, Robot | Liar! |

The full list is in [`manifest.json`](manifest.json) (number, file, passage, book, chapter). The background file names carry the passage name, so `omarchy theme bg current` prints it.

## Install

```sh
omarchy theme install https://github.com/bjcatar/omarchy-theme-asimov
```

This installs it as the theme `theme-asimov`. Use `omarchy theme bg next` to step through the backgrounds, or the [switcher](switcher/README.md) for fixed, random and story-order modes with a morning timer.

## Palette

`colors.toml` is pulled from the batch art: the amber of the lit scenes for the accent, the blue-black of the shadows for the backgrounds, and warm off-white for the text. `icons.theme` is `Yaru-yellow`, `keyboard.rgb` is the accent, and `chromium.theme` is the desktop background colour.

## Artwork

The images are original AI-assisted artwork, made for this theme. They are 3840x2160 WebP (quality 88), upscaled from 1280x720 originals with SwinIR-L.

## Licence

The MIT licence in [LICENSE](LICENSE) covers the theme configuration and the switcher code.
