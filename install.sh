#!/bin/bash
# Installs Tahoe Day and Tahoe Night, their desktop (glass icons, capsule bar,
# lock screen) and the automatic day/night switch.
#
#   ./install.sh
#   omarchy theme set tahoe-day      # or tahoe-night
#
# Commands and hooks that already exist and differ are kept next to the new
# ones as *.~N~.
set -euo pipefail

root=$(cd "$(dirname "$0")" && pwd)
config="${XDG_CONFIG_HOME:-$HOME/.config}"
omarchy="$config/omarchy"
bin="$HOME/.local/bin"
units="$config/systemd/user"
capsule="${USER:-$(id -un)}.capsule"

say() { printf '\033[1;34m::\033[0m %s\n' "$*"; }

command -v omarchy >/dev/null || { echo "Omarchy was not found: this theme is for Omarchy." >&2; exit 1; }

say "Themes"
# Start from clean folders. A lite version installed with `omarchy theme
# install` leaves a .git folder behind, and Omarchy would then ignore the
# Lua and terminal files of the full theme.
rm -rf "$omarchy/themes/tahoe-day" "$omarchy/themes/tahoe-night"
mkdir -p "$omarchy/themes/tahoe-day" "$omarchy/themes/tahoe-night"
cp -r "$root/light/." "$omarchy/themes/tahoe-day/"
cp -r "$root/dark/." "$omarchy/themes/tahoe-night/"

say "Glass icons (tahoe-glass-blue)"
mkdir -p "$omarchy/icons"
rm -rf "$omarchy/icons/tahoe-glass-blue"
cp -r "$root/desktop/icons/tahoe-glass-blue" "$omarchy/icons/"

say "Capsule bar ($capsule)"
mkdir -p "$omarchy/plugins/$capsule"
for f in manifest.json Capsule.qml; do
  sed "s/paradoxe\.capsule/$capsule/g" "$root/desktop/capsule/$f" >"$omarchy/plugins/$capsule/$f"
done

say "Commands: tahoe-daynight, tahoe-lock, tahoe-lens"
mkdir -p "$bin"
install -m 755 --backup=numbered \
  "$root/auto-switch/tahoe-daynight" "$root/desktop/tahoe-lock" "$root/desktop/tahoe-lens" "$bin/"

say "Omarchy hooks"
mkdir -p "$omarchy/hooks/theme-set.d" "$omarchy/hooks/post-boot.d" "$omarchy/hooks/post-update.d"
# An earlier version of this repo installed a smaller hook that this one replaces.
rm -f "$omarchy/hooks/theme-set.d/30-tahoe-daynight"
install -m 755 --backup=numbered "$root/desktop/hooks/30-tahoe-desktop" "$omarchy/hooks/theme-set.d/"
install -m 755 --backup=numbered "$root/desktop/hooks/30-tahoe-lock" "$omarchy/hooks/post-boot.d/"
install -m 755 --backup=numbered "$root/desktop/hooks/30-tahoe-lock" "$omarchy/hooks/post-update.d/"

say "Day/night timer"
mkdir -p "$units"
install -m 644 "$root/auto-switch/systemd/tahoe-daynight.service" \
  "$root/auto-switch/systemd/tahoe-daynight.timer" "$units/"
systemctl --user daemon-reload
systemctl --user enable --now tahoe-daynight.timer >/dev/null

omarchy-shell -q shell rescanPlugins

if ! fc-list 2>/dev/null | grep -q "Inter Variable"; then
  echo
  echo "Optional: menus and the launcher are drawn in Inter, which isn't installed."
  echo "  sudo pacman -S inter-font"
fi

echo
say "Done. Now pick a variant:"
echo "  omarchy theme set tahoe-day      # or tahoe-night"
echo "  tahoe-daynight status            # today's sunrise and sunset"
