import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// The bar as a floating glass capsule (Tahoe themes).
//
// This widget goes first in the left section. It does two things: it draws a
// rounded capsule on the bar surface itself, beneath all other widgets, and
// it takes up just enough width that the first widget doesn't overlap the
// rounded end. At the other end, an omarchy.spacer of the same width balances
// it.
//
// It goes with two theme settings (shell.toml, [bar] section): a bar
// background with opacity 0, so only the capsule remains, and a taller bar,
// to leave some room around it. Hyprland blurs what is behind the capsule, so
// the bar background must stay on "glassy".
//
// The glass takes the theme's background colour: dark with a dark theme,
// light with a light theme. When light, it is denser (0.72 instead of 0.42),
// because nothing darkens what is behind it: the bar's dark text must stay
// readable even over a black wallpaper.
//
// Optional settings on the widget's entry in shell.json, in pixels at font
// size 12: inset (screen edge → capsule), gap (bar edge → capsule), pad
// (capsule end → first widget), alpha (glass opacity, above 0.3 for the blur
// to apply; without it, it follows the theme).
BarWidget {
  id: root
  moduleName: "paradoxe.capsule"

  readonly property int inset: Style.space(Number(setting("inset", 8)))
  readonly property int gap: Style.space(Number(setting("gap", 4)))
  readonly property int pad: Style.space(Number(setting("pad", 14)))
  readonly property real chosenAlpha: Number(setting("alpha", NaN))
  readonly property real glassAlpha: isNaN(chosenAlpha) ? (light ? 0.72 : 0.42) : Math.max(0.32, Math.min(1, chosenAlpha))

  // The bar starts its content 8 from the edge: add whatever is missing.
  readonly property int lead: Math.max(0, inset + pad - Style.space(8))
  implicitWidth: vertical ? barSize : lead
  implicitHeight: vertical ? lead : barSize

  // The bar surface on this screen. With no background at all (bar set to
  // "none"), the capsule hides too: the text then takes the colour that suits
  // the wallpaper, not the theme's.
  readonly property Item surface: root.Window.contentItem
  readonly property bool shown: surface !== null && bar !== null && !bar.transparent
  readonly property color tint: Commons.Color.background
  // A light theme is recognised by the brightness of its background.
  readonly property bool light: 0.2126 * tint.r + 0.7152 * tint.g + 0.0722 * tint.b > 0.5

  Item {
    id: capsule
    parent: root.surface !== null ? root.surface : root
    visible: root.shown
    z: -1

    x: root.vertical ? root.gap : root.inset
    y: root.vertical ? root.inset : root.gap
    width: parent ? Math.max(0, parent.width - 2 * x) : 0
    height: parent ? Math.max(0, parent.height - 2 * y) : 0

    readonly property real round: Math.min(width, height) / 2

    // A thin dark outline that sets the capsule apart from a light wallpaper.
    Rectangle {
      anchors.fill: parent
      anchors.margins: -1
      radius: capsule.round + 1
      color: "transparent"
      border.width: 1
      border.color: root.light ? Qt.rgba(0.04, 0.12, 0.30, 0.18) : Qt.rgba(0, 0, 0, 0.20)
    }

    // The glass, with the same bright edge as menus and popups.
    BorderSurface {
      anchors.fill: parent
      radius: capsule.round
      color: Qt.rgba(root.tint.r, root.tint.g, root.tint.b, root.glassAlpha)
      borderSpec: Border.surfaceSpec("popups", "border", Commons.Color.popups.border, 1)
    }

    // The sheen: brighter on the lit side, a faint echo on the opposite one.
    Rectangle {
      anchors.fill: parent
      anchors.margins: 1
      radius: Math.max(0, capsule.round - 1)
      gradient: Gradient {
        orientation: root.vertical ? Gradient.Horizontal : Gradient.Vertical
        GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, root.light ? 0.50 : 0.14) }
        GradientStop { position: 0.5; color: Qt.rgba(1, 1, 1, root.light ? 0.08 : 0.02) }
        GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, root.light ? 0.26 : 0.06) }
      }
    }
  }
}
