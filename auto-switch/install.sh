#!/bin/bash
# Installe les thèmes Tahoe Day / Tahoe Night et le changement automatique
# selon l'heure (lever et coucher du soleil).
set -e
here=$(cd "$(dirname "$0")" && pwd)
root=$(dirname "$here")
themes="$HOME/.config/omarchy/themes"
hooks="$HOME/.config/omarchy/hooks/theme-set.d"

mkdir -p "$themes/tahoe-day" "$themes/tahoe-night" "$HOME/.local/bin" \
  "$HOME/.config/systemd/user" "$hooks"
cp -r "$root/light/." "$themes/tahoe-day/"
cp -r "$root/dark/." "$themes/tahoe-night/"
install -m 755 "$here/tahoe-daynight" "$HOME/.local/bin/tahoe-daynight"
install -m 644 "$here/systemd/tahoe-daynight.service" "$here/systemd/tahoe-daynight.timer" \
  "$HOME/.config/systemd/user/"

# Le hook n'est posé que si aucun hook Tahoe ne fait déjà ce travail.
if [[ ! -e $hooks/30-tahoe-desktop ]]; then
  install -m 755 "$here/30-tahoe-daynight-hook" "$hooks/30-tahoe-daynight"
fi

systemctl --user daemon-reload
systemctl --user enable --now tahoe-daynight.timer
echo "Installé. Choisis Tahoe Day ou Tahoe Night, puis : tahoe-daynight status"
