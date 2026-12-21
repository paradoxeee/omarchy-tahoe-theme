# omarchy-tahoe-theme

Tahoe Day et Tahoe Night : deux thèmes Omarchy en verre liquide, qui
changent tout seuls au lever et au coucher du soleil.

- `light/` — **Tahoe Day** : bleu et blanc, pour la journée (dossier de thème `tahoe-day`).
- `dark/` — **Tahoe Night** : bleu et noir, pour le soir (dossier de thème `tahoe-night`).
- `auto-switch/` — le changement automatique selon l'heure :
  - `tahoe-daynight` : le script (à mettre dans `~/.local/bin/`). Day du lever au
    coucher du soleil, Night le reste du temps ; heures calculées pour la ville du
    fuseau horaire du PC, sans réseau (repli : 7 h / 19 h).
  - `systemd/` : le service et le timer (toutes les 5 minutes) pour
    `~/.config/systemd/user/`.
  - `30-tahoe-daynight-hook` : hook `theme-set.d` qui retient un choix manuel
    jusqu'à la prochaine limite.
  - `install.sh` : installe tout d'un coup.

## Installation

```bash
git clone https://github.com/<toi>/omarchy-tahoe-theme
cd omarchy-tahoe-theme
./auto-switch/install.sh
omarchy theme set tahoe-day   # ou tahoe-night
```

## Commandes

```
tahoe-daynight status   # thème, lieu, heures du jour
tahoe-daynight now      # applique ce qui convient à l'heure
tahoe-daynight day      # passe au jour
tahoe-daynight night    # passe à la nuit
```

Lieu plus précis : `~/.config/tahoe-daynight.conf` avec `latitude = …` et `longitude = …`.
