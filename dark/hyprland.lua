-- Tahoe Night: window edges, and the default glass for applications.
--
-- Loaded after Omarchy's settings but before ~/.config/hypr/windows.lua,
-- so your own per-app rules (Discord, editors, Spotify...) take precedence
-- over these.

-- Glass edge: light enters at the top left and comes back out, fainter,
-- at the bottom right.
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

-- Applications draw a solid background: they become glass by fading
-- slightly as a whole, which lets them pick up the blue behind them.
-- Except those whose content must stay exact: web pages, images, video,
-- documents, games. Terminals and browsers have their own rule in
-- look.lua.
local exact = table.concat({
  -- Browsers and web apps.
  "[fF]irefox.*", "zen.*", "librewolf.*", "(google-)?[cC]hrom.*", "[bB]rave.*", "[mM]icrosoft-edge.*", "[vV]ivaldi.*", "helium.*",
  -- Images and video.
  "mpv", "vlc", "org\\.videolan\\.VLC", "io\\.github\\.celluloid_player\\.Celluloid", "imv", "omaview", "omacut", "omasnap",
  "org\\.kde\\.kdenlive", "[pP]inta", "[gG]imp.*", "org\\.inkscape\\.Inkscape", "krita", "resolve", "com\\.obsproject\\.Studio",
  -- Documents.
  "libreoffice.*", "soffice.*", "org\\.gnome\\.Papers", "papers", "com\\.github\\.xournalpp\\.xournalpp",
  -- Games and remote desktops.
  "[sS]team", "steamwebhelper", "steam_app_.*", "gamescope", ".*\\.exe", "com\\.moonlight_stream\\.Moonlight", "[zZ]oom.*",
}, "|")

o.window("negative:^(" .. exact .. ")$", { opacity = "0.82 0.76 1" })
