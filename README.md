<h1 align="center">Tahoe</h1>

<p align="center">
  <b>Liquid-glass light and dark themes for <a href="https://omarchy.org">Omarchy</a>,<br>
  that switch on their own at sunrise and sunset.</b>
</p>

<p align="center">
  <img src="screenshots/hero.webp" alt="Tahoe Day and Tahoe Night, split diagonally across the same desktop" width="100%">
</p>

<p align="center">
  <img alt="Omarchy 4.6" src="https://img.shields.io/badge/Omarchy-4.6-0a63d8?style=flat-square">
  <img alt="Hyprland 0.57" src="https://img.shields.io/badge/Hyprland-0.57-3d9bff?style=flat-square">
  <img alt="Light and dark" src="https://img.shields.io/badge/variants-Day%20%2B%20Night-0e1d3a?style=flat-square">
  <img alt="License: GPL-3.0" src="https://img.shields.io/badge/license-GPL--3.0-4f5d78?style=flat-square">
</p>

---

Every screenshot here is a real capture of the desktop, taken with `grim` at
2560×1600. Nothing is mocked up.

- **Glass windows.** Each window is a lens: a curved edge that bends and tints
  whatever sits behind it, with a thin line of light instead of a coloured border.
- **Glass terminal.** kitty and foot get a translucent background of their own,
  so the window stays solid and the text stays perfectly sharp.
- **Everything follows.** The bar, launcher, menus, notifications, dock and the
  terminal palette all take the same colours and the same glass.
- **Glass icons.** 113 app icons, each a pane of blue-tinted glass lit from the
  top left, with the app's mark in frosted white.
- **A floating bar.** The bar becomes a glass capsule that floats over the desktop.
- **A real lock screen.** The time and date sit above the password field.
- **Day by sunlight.** Tahoe Day from sunrise to sunset, Tahoe Night after that.
  Times are worked out every day for your city, offline.
- **Calm motion.** Soft easing with no bounce, and nothing longer than 400 ms.

## Tahoe Day

*Blue and white for the daytime. The white is slightly blue so it doesn't glare,
the text is navy, and the accent is a clear blue.*

<p align="center">
  <img src="screenshots/day-terminal.webp" alt="Tahoe Day: fastfetch and Neovim in glass kitty windows" width="100%">
</p>

<table>
  <tr>
    <td width="50%"><img src="screenshots/day-apps.webp" alt="Tahoe Day app launcher with glass icons"></td>
    <td width="50%"><img src="screenshots/day-menu.webp" alt="Tahoe Day Omarchy menu"></td>
  </tr>
  <tr>
    <td align="center"><sub>App launcher</sub></td>
    <td align="center"><sub>Omarchy menu</sub></td>
  </tr>
</table>

## Tahoe Night

*Blue and black for the evening. A deep, barely blue black, near-white text, and
blue wherever there is light: the accent, selections, glass edges.*

<p align="center">
  <img src="screenshots/night-terminal.webp" alt="Tahoe Night: fastfetch and Neovim in glass kitty windows" width="100%">
</p>

<table>
  <tr>
    <td width="50%"><img src="screenshots/night-apps.webp" alt="Tahoe Night app launcher with glass icons"></td>
    <td width="50%"><img src="screenshots/night-menu.webp" alt="Tahoe Night Omarchy menu"></td>
  </tr>
  <tr>
    <td align="center"><sub>App launcher</sub></td>
    <td align="center"><sub>Omarchy menu</sub></td>
  </tr>
</table>

<table>
  <tr>
    <td width="50%"><img src="screenshots/day-desktop.webp" alt="Tahoe Day empty desktop with the dock"></td>
    <td width="50%"><img src="screenshots/night-desktop.webp" alt="Tahoe Night empty desktop with the dock"></td>
  </tr>
  <tr>
    <td align="center"><sub>Day: <code>1-tahoe-light.jpg</code></sub></td>
    <td align="center"><sub>Night: <code>1-tahoe-dark.jpg</code></sub></td>
  </tr>
</table>

## Palette

| | Background | Foreground | Accent | Selection |
|---|---|---|---|---|
| **Day** | `#eaf0f9` | `#0e1d3a` | `#0a63d8` | `#b7d3ff` |
| **Night** | `#070b14` | `#eaf1ff` | `#3d9bff` | `#0f4fb0` |

Each variant comes with three wallpapers in its `backgrounds/` folder.

## Install

```bash
git clone https://github.com/paradoxeee/omarchy-tahoe-theme
cd omarchy-tahoe-theme
./install.sh
omarchy theme set tahoe-day     # or tahoe-night
```

Optional, for the menu and launcher font: `sudo pacman -S inter-font`.

`install.sh` copies:

| From | To |
|---|---|
| `light/` | `~/.config/omarchy/themes/tahoe-day/` |
| `dark/` | `~/.config/omarchy/themes/tahoe-night/` |
| `desktop/icons/tahoe-glass-blue/` | `~/.config/omarchy/icons/` |
| `desktop/capsule/` | `~/.config/omarchy/plugins/<you>.capsule/` |
| `auto-switch/tahoe-daynight`, `desktop/tahoe-lock`, `desktop/tahoe-lens` | `~/.local/bin/` |
| `desktop/hooks/30-tahoe-desktop` | `~/.config/omarchy/hooks/theme-set.d/` |
| `desktop/hooks/30-tahoe-lock` | `~/.config/omarchy/hooks/post-boot.d/` and `post-update.d/` |
| `auto-switch/systemd/*` | `~/.config/systemd/user/` (the timer is enabled) |

If you only want the colours, copy `light/` or `dark/` into
`~/.config/omarchy/themes/` and skip the rest. In that case set
`background-alpha = 1.0` in its `shell.toml`: the bar is drawn by the capsule,
and without it the bar would have no background.

## The Tahoe desktop

The icons, the capsule bar and the lock screen are global shell settings, not
theme files. The `30-tahoe-desktop` hook takes care of them:

- **When you switch to Tahoe Day or Night,** it notes what you had, then turns on
  the glass dock and bar, the `tahoe-glass-blue` icons, the capsule and the Tahoe
  lock screen.
- **While you stay in Tahoe,** anything you change by hand stays as you set it.
- **When you switch to another theme,** it puts back exactly what you had before.

The lock screen is built on your machine from Omarchy's own lock module, with
only the clock block added: password and fingerprint handling remain Omarchy's
code. After every `omarchy update` (and at boot) it is rebuilt if Omarchy's
module changed. If the clock can no longer be added, Omarchy's lock screen takes
over again.

```console
$ tahoe-lock preview      # show the lock screen without locking (click to close)
$ tahoe-lock off          # back to Omarchy's lock screen; Tahoe won't turn it on again
$ tahoe-lock on
$ tahoe-lens off          # plain frosted glass instead of the lens, nearly free on the GPU
$ tahoe-lens on
```

### Lite versions

Just want the colours? [Tahoe Day](https://github.com/paradoxeee/omarchy-tahoe-day-theme)
and [Tahoe Night](https://github.com/paradoxeee/omarchy-tahoe-night-theme) also
come as lite themes for `omarchy theme install`, with the palette, shell colours
and wallpapers. Omarchy doesn't let a theme installed from git ship Lua or
terminal configs, so the glass, icons, capsule bar, lock screen and day/night
switch need the full install above. Running `./install.sh` later upgrades a lite
install in place.

## Day and night, automatically

A systemd timer runs `tahoe-daynight` every five minutes. It only acts once per
period, on the first run after sunrise or sunset:

- **Where you are.** Your location comes from the PC's time zone
  (`Asia/Bangkok` → Bangkok), looked up in the system's own zone table. No
  network needed, and it follows you when you travel.
- **Your choice holds.** If you switch theme by hand, that choice stays until
  the next sunrise or sunset.
- **Never under the lock.** Nothing changes while the screensaver runs or the
  session is locked; the switch happens when you come back.
- **A fallback.** If your location is unknown, or the sun doesn't rise or set
  that day, it uses 07:00 and 19:00.

```console
$ tahoe-daynight status     # theme, location, today's sunrise and sunset
$ tahoe-daynight now        # apply what fits the current time
$ tahoe-daynight day        # switch to Day now
$ tahoe-daynight night      # switch to Night now
```

For a more precise location, create `~/.config/tahoe-daynight.conf`:

```ini
latitude = 48.8566
longitude = 2.3522
```

To turn it off: `systemctl --user disable --now tahoe-daynight.timer`.

## What's inside each theme

| File | What it does |
|---|---|
| `colors.toml` | The palette every Omarchy app is generated from |
| `look.lua` | Glass material, lens edge, shadows, rounded corners, animations |
| `hyprland.lua` | Per-app glass: apps turn into glass, except browsers, images, video, documents and games, which stay exact |
| `kitty.conf` / `foot.ini` | Terminal colours and translucent background |
| `shell.toml` | Bar, launcher, menus and notification surfaces |
| `backgrounds/` | Three wallpapers |

## Good to know

- **Performance.** At rest the liquid-glass lens costs nothing. During an
  animation it uses about a third of the GPU. On battery, or if an animation
  stutters, `tahoe-lens off`.
- **Font.** Menus and the launcher use [Inter](https://rsms.me/inter/) when it
  is installed. The bar and terminals keep your `omarchy font set` font.
- **The dock** stays hidden by default (it shows at the screen edge). To keep it
  out: `omarchy dock visibility always`, then `hyprctl reload`.

## Uninstall

```bash
omarchy theme set <another-theme>   # puts your bar, dock, icons and lock screen back
./uninstall.sh
```

## Credits and license

Tahoe is free software, released under the
[GNU General Public License v3.0](LICENSE). You can use, share and modify it, as
long as what you share stays under the same license.

The `tahoe-glass-blue` icons are derived from
[MacTahoe-icon-theme](https://github.com/vinceliuice/MacTahoe-icon-theme) by
vinceliuice and are released under the GPL-3.0, like the original: see
`desktop/icons/tahoe-glass-blue/COPYING`. `tools/glass.py` in the same folder
rebuilds them, in any tint.
