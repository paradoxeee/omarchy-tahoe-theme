#!/bin/bash
# Removes everything install.sh put in place.
#
# Switch to another theme first (`omarchy theme set <name>`): leaving Tahoe
# puts back the bar, dock, icons and lock screen you had before.
set -euo pipefail

config="${XDG_CONFIG_HOME:-$HOME/.config}"
omarchy="$config/omarchy"
bin="$HOME/.local/bin"
user="${USER:-$(id -un)}"

case $(omarchy theme current 2>/dev/null) in
  "Tahoe Day" | "Tahoe Night")
    echo "Switch to another theme first: omarchy theme set <name>" >&2
    exit 1
    ;;
esac

systemctl --user disable --now tahoe-daynight.timer 2>/dev/null || true
rm -f "$config/systemd/user/tahoe-daynight.service" "$config/systemd/user/tahoe-daynight.timer"
systemctl --user daemon-reload

omarchy plugin disable "$user.capsule" >/dev/null 2>&1 || true
omarchy plugin disable "$user.lock" >/dev/null 2>&1 || true
rm -rf "$omarchy/plugins/$user.capsule" "$omarchy/plugins/$user.lock"

if [[ $(omarchy icons current 2>/dev/null) != "Tahoe Glass Blue" ]]; then
  rm -rf "$omarchy/icons/tahoe-glass-blue"
fi

rm -rf "$omarchy/themes/tahoe-day" "$omarchy/themes/tahoe-night"
rm -f "$bin/tahoe-daynight" "$bin/tahoe-lock" "$bin/tahoe-lens" \
  "$omarchy/hooks/theme-set.d/30-tahoe-desktop" \
  "$omarchy/hooks/theme-set.d/30-tahoe-daynight" \
  "$omarchy/hooks/post-boot.d/30-tahoe-lock" \
  "$omarchy/hooks/post-update.d/30-tahoe-lock"

omarchy-shell -q shell rescanPlugins
echo "Tahoe removed."
