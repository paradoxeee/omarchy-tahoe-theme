-- Tahoe Night : la matière et le mouvement des fenêtres.
--
-- Chargé en tout dernier par ~/.config/hypr/hyprland.lua, donc après
-- looknfeel.lua, windows.lua et les bascules Omarchy : ces réglages ne valent
-- que tant que ce thème est actif. Changer de thème rend la main à
-- looknfeel.lua.

-- Les réglages propres à cette variante. Tout le reste du fichier est le même
-- dans tahoe, tahoe-day et tahoe-night : pour changer la forme ou le
-- mouvement, reporte la modification dans les trois.
local V = {
  -- Voile posé sur les fenêtres inactives.
  dim = 0.07,
  shadow = "rgba(00020a99)",
  shadow_inactive = "rgba(00020a4d)",
  -- La lumière qui s'accroche à l'intérieur de l'arête du verre.
  glow = "rgba(bcd8ff30)",
  glow_inactive = "rgba(bcd8ff14)",
  -- Luminosité de ce qu'on voit à travers le verre, avec la lentille puis
  -- sans (`tahoe-lens off`) : réglées pour donner le même contraste au texte.
  brightness = 0.7,
  brightness_plain = 0.6,
  -- Le verre ravive les couleurs de ce qu'il recouvre.
  vibrancy = 0.9,
  vibrancy_darkness = 0.5,
  -- La couleur du thème dans la masse du verre ; l'alpha règle l'absorption.
  tint = "rgba(0a2c8c80)",
}

-- Verre liquide : chaque surface translucide devient une lentille, avec une
-- arête bombée qui dévie et irise ce qu'il y a derrière. Au repos cela ne
-- coûte rien ; pendant une animation, environ un tiers de la carte graphique.
-- `tahoe-lens off` revient à un verre dépoli simple, presque gratuit.
local function lens_enabled()
  local state_home = os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state")
  local off = io.open(state_home .. "/omarchy/tahoe-lens-off")
  if off then
    off:close()
    return false
  end

  return true
end

local lens = lens_enabled()

hl.config({
  general = {
    -- Un filet de lumière, pas un cadre. La fenêtre active se lit à son arête
    -- plus vive, à son ombre et au léger voile posé sur les autres.
    border_size = 1,
  },

  decoration = {
    rounding = 20,
    -- Au-delà de 2 le coin n'est plus un quart de cercle mais une courbe
    -- continue, celle des fenêtres et des icônes d'un Mac.
    rounding_power = 3.0,

    -- La transparence se règle fenêtre par fenêtre, plus bas et dans le
    -- hyprland.lua du thème, pas globalement.
    active_opacity = 1.0,
    inactive_opacity = 1.0,
    dim_inactive = true,
    dim_strength = V.dim,

    shadow = {
      enabled = true,
      range = 40,
      render_power = 3,
      -- La lumière vient d'en haut : l'ombre tombe sous la fenêtre.
      offset = { 0, 12 },
      color = V.shadow,
      color_inactive = V.shadow_inactive,
    },

    glow = {
      enabled = true,
      range = 14,
      render_power = 3,
      color = V.glow,
      color_inactive = V.glow_inactive,
    },

    blur = {
      enabled = true,
      variant = lens and "acrylic" or "kawase",
      size = 8,
      passes = 3,
      new_optimizations = true,
      xray = false,
      popups = true,
      noise = 0.02,
      contrast = 1.0,
      brightness = lens and V.brightness or V.brightness_plain,
      vibrancy = V.vibrancy,
      vibrancy_darkness = V.vibrancy_darkness,

      acrylic = {
        -- Déviation de l'image dans l'arête bombée, et largeur de cette arête :
        -- c'est elle qui fait la lentille, comme le bord d'une goutte.
        refraction = 40,
        bulb = 40,
        -- Part de l'arrière-plan qui traverse net. Assez pour deviner ce qu'il
        -- y a derrière, pas assez pour qu'un texte se mêle à celui du dessus.
        clarity = 0.12,
        -- Léger liseré coloré dans l'arête, comme dans du vrai verre.
        aberration = 0.08,
        tint = V.tint,
      },
    },
  },
})

-- Terminaux : leur verre vient de leur propre fond translucide (kitty.conf du
-- thème). La fenêtre, elle, reste pleine, donc le texte est parfaitement net.
o.window({ tag = "terminal" }, { opacity = "1 1 1" })

-- Navigateurs : pleins. Le contenu d'une page n'est pas du verre, et une
-- vidéo derrière une vitre ferait recalculer la lentille à chaque image.
o.window({ tag = "chromium-based-browser" }, { opacity = "1 1 1" })
o.window({ tag = "firefox-based-browser" }, { opacity = "1 1 1" })

-- La police du lanceur d'applications et des menus : Inter, la plus proche de
-- celle d'Apple parmi les polices libres (installée dans ~/.local/share/fonts).
-- La barre et les terminaux gardent la police à chasse fixe d'`omarchy font set`.
-- Le shell ne lit ce réglage qu'à son démarrage : le crochet 30-tahoe-desktop
-- le relance quand la valeur change, en entrant dans le thème ou en le quittant.
hl.env("OMARCHY_MENU_FONT", "Inter Variable")

-- Le dock est masqué par défaut. Si tu le sors en permanence
-- (`omarchy dock visibility always`), il ne réserve pas sa place et
-- recouvrirait le bord des fenêtres : l'écart extérieur s'agrandit alors de
-- son côté et les fenêtres s'arrêtent avant lui. Relu à chaque rechargement
-- d'Hyprland : après avoir changé ce réglage, lancer `hyprctl reload`.
local dock_clearance = 56

local function dock_setting()
  local config_home = os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")
  local file = io.open(config_home .. "/omarchy/shell.json")
  if not file then
    return nil
  end

  local json = file:read("*a")
  file:close()

  local dock = json:match('"dock"%s*:%s*(%b{})')
  if not dock then
    return nil
  end

  return dock:match('"visibility"%s*:%s*"([%w-]+)"'), dock:match('"position"%s*:%s*"(%a+)"') or "bottom"
end

-- Un shell.json illisible ne doit jamais casser la configuration d'Hyprland.
pcall(function()
  local visibility, side = dock_setting()
  if visibility ~= "always" then
    return
  end

  local gaps = hl.get_config("general.gaps_out")
  if type(gaps) == "table" and type(gaps[side]) == "number" then
    gaps[side] = gaps[side] + dock_clearance
    hl.config({ general = { gaps_out = gaps } })
  end
end)

-- Le même verre derrière toutes les surfaces du shell.
hl.layer_rule({
  match = {
    namespace = "^omarchy-(bar|dock|dock-apps|dock-preview|menu|notifications|osd|polkit|reminders|clipboard|emojis|image-selector|keyboard-panel|network-qr)$",
  },
  blur = true,
  ignore_alpha = 0.3,
})

-- Les notifications arrivent par le bord, comme sur un Mac.
hl.layer_rule({
  match = { namespace = "^omarchy-notifications$" },
  animation = "slide right",
})

-- Mouvement : des décélérations douces, jamais de rebond, rien au-delà de
-- 400 ms. À 165 Hz, c'est la courbe qui fait la fluidité, pas la durée.
hl.curve("tahoeOut", { type = "bezier", points = { { 0.32, 0.72 }, { 0.0, 1.0 } } })
hl.curve("tahoeGlide", { type = "bezier", points = { { 0.22, 1.0 }, { 0.36, 1.0 } } })

-- Une fenêtre grandit en apparaissant et se retire en fondant.
hl.animation({ leaf = "windows", enabled = true, speed = 3.6, bezier = "tahoeOut" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 3.4, bezier = "tahoeOut", style = "popin 90%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2.2, bezier = "tahoeOut", style = "popin 94%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 3.6, bezier = "tahoeOut" })

hl.animation({ leaf = "fade", enabled = true, speed = 2.6, bezier = "tahoeOut" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 2.4, bezier = "tahoeOut" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.8, bezier = "tahoeOut" })
hl.animation({ leaf = "fadeSwitch", enabled = true, speed = 2.0, bezier = "tahoeOut" })
hl.animation({ leaf = "fadeShadow", enabled = true, speed = 2.6, bezier = "tahoeOut" })
hl.animation({ leaf = "fadeDim", enabled = true, speed = 2.6, bezier = "tahoeOut" })

-- Menus et panneaux : un fondu avec un soupçon d'échelle.
hl.animation({ leaf = "layers", enabled = true, speed = 2.8, bezier = "tahoeOut", style = "popin 96%" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 2.8, bezier = "tahoeOut", style = "popin 96%" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1.8, bezier = "tahoeOut", style = "fade" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 2.2, bezier = "tahoeOut" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.6, bezier = "tahoeOut" })

-- Les espaces de travail glissent d'un seul geste.
hl.animation({ leaf = "workspaces", enabled = true, speed = 4.2, bezier = "tahoeGlide", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3.6, bezier = "tahoeOut", style = "slidevert" })

hl.animation({ leaf = "border", enabled = true, speed = 2.6, bezier = "tahoeOut" })
-- Une bordure qui tourne en boucle redessine l'écran 165 fois par seconde
-- même quand rien ne bouge.
hl.animation({ leaf = "borderangle", enabled = false })
