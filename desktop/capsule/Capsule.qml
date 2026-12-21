import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// La barre en capsule de verre flottante (thème Tahoe).
//
// Ce widget se place en tout premier dans la section gauche. Il fait deux
// choses : il dessine une capsule arrondie sur la surface même de la barre,
// sous tous les autres widgets, et il occupe la largeur qu'il faut pour que le
// premier widget ne morde pas sur le bout arrondi. À l'autre bout, un
// omarchy.spacer de la même largeur fait le pendant.
//
// Il va avec deux réglages du thème (shell.toml, section [bar]) : un fond de
// barre d'opacité 0, pour qu'il ne reste que la capsule, et une barre plus
// haute, pour laisser de l'air autour. Hyprland floute ce qui est derrière la
// capsule : le fond de la barre doit donc rester sur « glassy ».
//
// Le verre prend la couleur de fond du thème : sombre avec un thème sombre,
// clair avec un thème clair. Clair, il est plus dense (0.72 au lieu de 0.42),
// parce que rien n'assombrit ce qu'il y a derrière lui : le texte foncé de la
// barre doit rester lisible même par-dessus un fond d'écran noir.
//
// Réglages possibles sur l'entrée du widget dans shell.json, en pixels à la
// taille de police 12 : inset (bord de l'écran → capsule), gap (bord de la
// barre → capsule), pad (bout de la capsule → premier widget), alpha (opacité
// du verre, au-dessus de 0.3 pour que le flou s'applique ; sans ce réglage,
// elle suit le thème).
BarWidget {
  id: root
  moduleName: "paradoxe.capsule"

  readonly property int inset: Style.space(Number(setting("inset", 8)))
  readonly property int gap: Style.space(Number(setting("gap", 4)))
  readonly property int pad: Style.space(Number(setting("pad", 14)))
  readonly property real chosenAlpha: Number(setting("alpha", NaN))
  readonly property real glassAlpha: isNaN(chosenAlpha) ? (light ? 0.72 : 0.42) : Math.max(0.32, Math.min(1, chosenAlpha))

  // La barre commence son contenu à 8 du bord : on ajoute ce qui manque.
  readonly property int lead: Math.max(0, inset + pad - Style.space(8))
  implicitWidth: vertical ? barSize : lead
  implicitHeight: vertical ? lead : barSize

  // La surface de la barre sur cet écran. Sans fond du tout (barre « none »),
  // la capsule s'efface aussi : le texte y prend la couleur qui convient au
  // fond d'écran, pas celle du thème.
  readonly property Item surface: root.Window.contentItem
  readonly property bool shown: surface !== null && bar !== null && !bar.transparent
  readonly property color tint: Commons.Color.background
  // Un thème clair se reconnaît à la luminosité de son fond.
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

    // Un filet sombre autour, qui détache la capsule d'un fond d'écran clair.
    Rectangle {
      anchors.fill: parent
      anchors.margins: -1
      radius: capsule.round + 1
      color: "transparent"
      border.width: 1
      border.color: root.light ? Qt.rgba(0.04, 0.12, 0.30, 0.18) : Qt.rgba(0, 0, 0, 0.20)
    }

    // Le verre, avec le même liseré lumineux que les menus et les popups.
    BorderSurface {
      anchors.fill: parent
      radius: capsule.round
      color: Qt.rgba(root.tint.r, root.tint.g, root.tint.b, root.glassAlpha)
      borderSpec: Border.surfaceSpec("popups", "border", Commons.Color.popups.border, 1)
    }

    // Le reflet : plus clair du côté de la lumière, un rappel à l'opposé.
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
