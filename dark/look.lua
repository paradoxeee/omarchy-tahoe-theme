-- Tahoe Night: the material and motion of windows.
--
-- Loaded last of all by ~/.config/hypr/hyprland.lua, so after
-- looknfeel.lua, windows.lua and the Omarchy toggles: these settings only
-- apply while this theme is active. Switching themes hands control back to
-- looknfeel.lua.

-- Settings specific to this variant. The rest of the file is the same in
-- tahoe, tahoe-day and tahoe-night: to change the shape or the motion,
-- make the change in all three.
local V = {
  -- Veil laid over inactive windows.
  dim = 0.07,
  shadow = "rgba(00020a99)",
  shadow_inactive = "rgba(00020a4d)",
  -- The light that catches on the inside of the glass edge.
  glow = "rgba(bcd8ff30)",
  glow_inactive = "rgba(bcd8ff14)",
  -- Brightness of what shows through the glass, with the lens and then
  -- without (`tahoe-lens off`): tuned to give text the same contrast.
  brightness = 0.7,
  brightness_plain = 0.6,
  -- The glass brightens the colours of whatever it covers.
  vibrancy = 0.9,
  vibrancy_darkness = 0.5,
  -- The theme colour in the body of the glass; alpha sets the absorption.
  tint = "rgba(0a2c8c80)",
}

-- Liquid glass: every translucent surface becomes a lens, with a rounded
-- edge that bends and iridesces what is behind it. At rest it costs
-- nothing; during an animation, about a third of the graphics card.
-- `tahoe-lens off` falls back to plain frosted glass, almost free.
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
    -- A thread of light, not a frame. The active window shows by its brighter
    -- edge, its shadow and the light veil laid over the others.
    border_size = 1,
  },

  decoration = {
    rounding = 20,
    -- Above 2 the corner is no longer a quarter circle but a continuous
    -- curve, like the windows and icons on a Mac.
    rounding_power = 3.0,

    -- Transparency is set per window, further down and in the theme's
    -- hyprland.lua, not globally.
    active_opacity = 1.0,
    inactive_opacity = 1.0,
    dim_inactive = true,
    dim_strength = V.dim,

    shadow = {
      enabled = true,
      range = 40,
      render_power = 3,
      -- Light comes from above: the shadow falls below the window.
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
        -- How much the image bends in the rounded edge, and that edge's width:
        -- this is what makes the lens, like the rim of a droplet.
        refraction = 40,
        bulb = 40,
        -- Share of the background that comes through sharp. Enough to make out
        -- what is behind, not enough for text to mix with the text on top.
        clarity = 0.12,
        -- A faint coloured fringe in the edge, as in real glass.
        aberration = 0.08,
        tint = V.tint,
      },
    },
  },
})

-- Terminals: their glass comes from their own translucent background (the
-- theme's kitty.conf). The window stays solid, so text is perfectly sharp.
o.window({ tag = "terminal" }, { opacity = "1 1 1" })

-- Browsers: solid. A page's content is not glass, and a video behind a
-- pane would make the lens recompute on every frame.
o.window({ tag = "chromium-based-browser" }, { opacity = "1 1 1" })
o.window({ tag = "firefox-based-browser" }, { opacity = "1 1 1" })

-- The font for the app launcher and menus: Inter, the closest free font to
-- Apple's (installed in ~/.local/share/fonts).
-- The bar and terminals keep the monospace font from `omarchy font set`.
-- The shell only reads this at startup: the 30-tahoe-desktop hook restarts
-- it when the value changes, on entering or leaving the theme.
hl.env("OMARCHY_MENU_FONT", "Inter Variable")

-- The dock is hidden by default. If you keep it always shown
-- (`omarchy dock visibility always`), it does not reserve its space and
-- would cover the window edges: the outer gap then grows on its side and
-- windows stop short of it. Read again on every Hyprland reload: after
-- changing that setting, run `hyprctl reload`.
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

-- An unreadable shell.json must never break the Hyprland config.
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

-- The same glass behind every shell surface.
hl.layer_rule({
  match = {
    namespace = "^omarchy-(bar|dock|dock-apps|dock-preview|menu|notifications|osd|polkit|reminders|clipboard|emojis|image-selector|keyboard-panel|network-qr)$",
  },
  blur = true,
  ignore_alpha = 0.3,
})

-- Notifications slide in from the edge, as on a Mac.
hl.layer_rule({
  match = { namespace = "^omarchy-notifications$" },
  animation = "slide right",
})

-- Motion: gentle deceleration, never a bounce, nothing longer than
-- 400 ms. At 165 Hz, smoothness comes from the curve, not the duration.
hl.curve("tahoeOut", { type = "bezier", points = { { 0.32, 0.72 }, { 0.0, 1.0 } } })
hl.curve("tahoeGlide", { type = "bezier", points = { { 0.22, 1.0 }, { 0.36, 1.0 } } })

-- A window grows as it appears and fades as it leaves.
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

-- Menus and panels: a fade with a hint of scaling.
hl.animation({ leaf = "layers", enabled = true, speed = 2.8, bezier = "tahoeOut", style = "popin 96%" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 2.8, bezier = "tahoeOut", style = "popin 96%" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1.8, bezier = "tahoeOut", style = "fade" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 2.2, bezier = "tahoeOut" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.6, bezier = "tahoeOut" })

-- Workspaces slide in one smooth motion.
hl.animation({ leaf = "workspaces", enabled = true, speed = 4.2, bezier = "tahoeGlide", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3.6, bezier = "tahoeOut", style = "slidevert" })

hl.animation({ leaf = "border", enabled = true, speed = 2.6, bezier = "tahoeOut" })
-- A border that keeps rotating redraws the screen 165 times a second
-- even when nothing moves.
hl.animation({ leaf = "borderangle", enabled = false })
