import QtQuick
import QtQuick.Shapes
import ".."

// Kotak yang diisi gradien layar. Dipakai bar dan jendela di tengah layar.
Item {
  id: root
  property real originX: 0
  property real originY: 0
  property real screenW: 1920
  property real screenH: 1080
  property real radius: 0
  property bool outlined: false

  Shape {
    anchors.fill: parent
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
      strokeWidth: root.outlined ? 1 : -1
      strokeColor: root.outlined ? Theme.line : "transparent"
      fillGradient: BezelGradient {
        originX: root.originX; originY: root.originY
        screenW: root.screenW; screenH: root.screenH
      }
      PathRectangle {
        width: root.width
        height: root.height
        radius: root.radius
      }
    }
  }
}
