-- Tahoe Night : l'arête des fenêtres, et le verre par défaut des applications.
--
-- Chargé après les réglages d'Omarchy mais avant ~/.config/hypr/windows.lua :
-- tes propres règles par application (Discord, éditeurs, Spotify...) passent
-- donc au-dessus de celles-ci.

-- Arête de verre : la lumière entre en haut à gauche et ressort, plus faible,
-- en bas à droite.
local rim = { colors = { "rgba(e6f0ffc0)", "rgba(9cc4ff38)", "rgba(9cc4ff18)", "rgba(d6e6ff70)" }, angle = 135 }
local rim_inactive = "rgba(cfe0ff1f)"

hl.config({
  general = {
    col = {
      active_border = rim,
      inactive_border = rim_inactive,
    },
  },

  group = {
    col = {
      border_active = rim,
      border_inactive = rim_inactive,
    },
  },
})

-- Les applications dessinent un fond plein : elles deviennent du verre en
-- s'estompant légèrement tout entières, et prennent ainsi le bleu du fond.
-- Sauf celles dont le contenu doit rester exact : pages web, images, vidéo,
-- documents, jeux. Les terminaux et les navigateurs ont leur règle dans
-- look.lua.
local exact = table.concat({
  -- Navigateurs et applications web.
  "[fF]irefox.*", "zen.*", "librewolf.*", "(google-)?[cC]hrom.*", "[bB]rave.*", "[mM]icrosoft-edge.*", "[vV]ivaldi.*", "helium.*",
  -- Images et vidéo.
  "mpv", "vlc", "org\\.videolan\\.VLC", "io\\.github\\.celluloid_player\\.Celluloid", "imv", "omaview", "omacut", "omasnap",
  "org\\.kde\\.kdenlive", "[pP]inta", "[gG]imp.*", "org\\.inkscape\\.Inkscape", "krita", "resolve", "com\\.obsproject\\.Studio",
  -- Documents.
  "libreoffice.*", "soffice.*", "org\\.gnome\\.Papers", "papers", "com\\.github\\.xournalpp\\.xournalpp",
  -- Jeux et écrans distants.
  "[sS]team", "steamwebhelper", "steam_app_.*", "gamescope", ".*\\.exe", "com\\.moonlight_stream\\.Moonlight", "[zZ]oom.*",
}, "|")

o.window("negative:^(" .. exact .. ")$", { opacity = "0.82 0.76 1" })
