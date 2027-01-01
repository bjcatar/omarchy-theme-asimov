# Asimov

![Preview](preview.webp)

A dark Omarchy theme with 105 original 4K backgrounds that follow the story order of Isaac Asimov's Robot, Empire and Foundation series, from "Robbie" in *I, Robot* to the end of *Foundation and Earth*. Each background is one passage.

> Original artwork inspired by Isaac Asimov's Robot, Empire and Foundation series; not affiliated

## Story order

Every background is named `NNNN-passage-name.webp`, where `NNNN` is its place in the global story order, from `0001` to `0105` with no gaps:

| Numbers | Series | Books |
|---|---|---|
| 0001–0043 | Robot | *I, Robot*, *The Rest of the Robots*, *The Bicentennial Man*, *The Caves of Steel*, *The Naked Sun*, *The Robots of Dawn*, *Robots and Empire* |
| 0044–0055 | Empire | *The Stars, Like Dust*, *The Currents of Space*, *Pebble in the Sky* |
| 0056–0105 | Foundation | *Prelude to Foundation*, *Forward the Foundation*, *Foundation*, *Foundation and Empire*, *Second Foundation*, *Foundation's Edge*, *Foundation and Earth* |

Because the names sort in story order, `omarchy theme bg next` steps through the story. The file name carries the passage name, so `omarchy theme bg current` prints it.

The full list is in [`manifest.json`](manifest.json): number, file, passage, book and chapter for all 105.

## Install

From the marketplace:

```sh
omarchy theme install theme-asimov
```

Or from the repository:

```sh
omarchy theme install https://github.com/bjcatar/omarchy-theme-asimov
```

Both install it as the theme `theme-asimov`.

A marketplace install copies the palette, the backgrounds, the previews, the licence and this README. It does not copy the switcher, the morning timer, the caption, or `manifest.json`.

## Supertheme (Omarchy 4.7+)

Omarchy 4.7 reads [`theme.toml`](theme.toml) for the whole look. Omarchy 4.6 ignores that file and keeps using [`colors.toml`](colors.toml), the backgrounds, and the other files it already knows. The 4.6 palette is unchanged.

On 4.7 the theme sets:

- the same dark palette as `colors.toml`
- a bar with the clock in the centre
- a lock screen with a large clock and date over a blurred wallpaper
- About and the screensaver from an original radiant mark in [`branding/mark.svg`](branding/mark.svg)
- unlock and shutdown pictures cut from backgrounds already in this repo

![Branding mark used for About and the screensaver](preview/mark.png)

![Lock screen preview: clock layout over a blurred wallpaper](preview/lock.webp)

The lock image is a still preview of the clock layout. Omarchy draws the live clock, date and password field.

![Unlock splash: Earth, Glowing Gray](preview/unlock.webp)

Unlock: *Earth, Glowing Gray*, *Foundation and Earth*, Part VII: Earth. Full size: [`splash/unlock.png`](splash/unlock.png) (3840x2160).

![Shutdown splash: The Third Crisis in the Vault](preview/shutdown.webp)

Shutdown: *The Third Crisis in the Vault*, *Foundation*, Part V: The Merchant Princes. Full size: [`splash/shutdown.png`](splash/shutdown.png) (3840x2160).

The splash captions use only the passage name, book and chapter. There is no intro video.

## Daily switcher and timer

The switcher (`switcher/asimov-bg`) has three modes:

- **fixed**: one background stays until you change it.
- **random**: a random passage.
- **story**: the next passage in story order each morning, with `jump` to any passage.

A systemd user timer runs the switcher every morning at 07:00. In story mode it moves to the next passage; in random mode it picks a new one; in fixed mode it does nothing.

If `~/.config/omarchy/themes/theme-asimov/switcher` exists, you installed from the repository and the scripts are already there:

```sh
S=~/.config/omarchy/themes/theme-asimov
$S/switcher/install-timer.sh
```

If that folder is missing, you installed from the marketplace. Fetch the extras from the repository:

```sh
git clone https://github.com/bjcatar/omarchy-theme-asimov.git ~/.local/share/omarchy-theme-asimov
cp ~/.local/share/omarchy-theme-asimov/manifest.json ~/.config/omarchy/themes/theme-asimov/manifest.json
~/.local/share/omarchy-theme-asimov/switcher/install-timer.sh
```

Keep the clone, because the timer runs the switcher from it. The installer needs no sudo or extra packages. `install-timer.sh --time HH:MM` changes the time, and `--uninstall` removes the timer.

```sh
asimov-bg status            # mode and passage on screen
asimov-bg mode story        # or: mode random, mode fixed [NUMBER]
asimov-bg jump 42           # go to passage 0042
asimov-bg next              # or: prev
```

More commands are in the [switcher README](https://github.com/bjcatar/omarchy-theme-asimov/blob/main/switcher/README.md).

## Caption

An optional Omarchy shell plugin that shows the passage name and book in a bottom corner of the desktop, dim and click-through, for example "Speedy Circling the Selenium Pool · I, Robot". It sits on the Bottom layer, above the wallpaper and below windows, so it only shows when the desktop is visible. Nothing is drawn into the images. It follows the live background, so it works with the switcher, `omarchy theme bg next` and the picker.

```sh
caption/install.sh --keybind    # from the repository install; --uninstall to remove
~/.local/share/omarchy-theme-asimov/caption/install.sh --keybind    # from a marketplace install
```

`manifest.json` holds the passage names and books, and the caption reads it from the installed theme folder, which is why the marketplace steps above copy it there. `--keybind` adds SUPER + ALT + I, which runs `asimov-bg now` to name the passage in a notification. Leave it out if you don't want the keybind.

## Update

If you installed from the repository:

```sh
~/.config/omarchy/themes/theme-asimov/scripts/update.sh
```

If you installed from the marketplace, update the clone and copy the new files into the installed theme:

```sh
C=~/.local/share/omarchy-theme-asimov
T=~/.config/omarchy/themes/theme-asimov
git -C "$C" pull --ff-only
cp "$C/manifest.json" "$T/manifest.json"
cp -au "$C/backgrounds/." "$T/backgrounds/"
ASIMOV_THEME_DIR="$T" "$C/scripts/update.sh" --refresh-only
```

Both refresh the copy Omarchy's background picker reads. `omarchy theme update` alone leaves that copy stale. Neither needs sudo.

## Palette

`colors.toml` is pulled from the art: the amber of the lit scenes for the accent, the blue-black of the shadows for the backgrounds, and warm off-white for the text. `icons.theme` is `Yaru-yellow`, `keyboard.rgb` is the accent, and `chromium.theme` is the desktop background colour.

## Artwork

The images are original AI-assisted artwork, made for this theme. They are 3840x2160 WebP (quality 88), upscaled from 1280x720 originals with SwinIR-L.

## Licence

The MIT licence in [LICENSE](LICENSE) covers the theme configuration and the switcher code.
