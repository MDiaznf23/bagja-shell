import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import ".."

PanelWindow {
  id: corner
  property bool atRight: false
  property bool atBottom: false
  readonly property int size: Theme.screenRadius + 1
  readonly property real screenW: screen ? screen.width : 1920
  readonly property real screenH: screen ? screen.height : 1080

  anchors { top: !atBottom; bottom: atBottom; left: !atRight; right: atRight }
  margins {
    top: atBottom ? 0 : -1
    bottom: atBottom ? -1 : 0
    left: atRight ? 0 : -1
    right: atRight ? -1 : 0
  }
  implicitWidth: size
  implicitHeight: size
  color: "transparent"
  mask: Region {}   // klik tembus ke aplikasi di bawahnya

  function pt(x, y) { return (atRight ? size - x : x) + " " + (atBottom ? size - y : y) }

  Shape {
    anchors.fill: parent
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
      strokeWidth: -1
      fillGradient: BezelGradient {
        originX: corner.atRight ? corner.screenW - Theme.sideWidth + 1 - corner.size : Theme.sideWidth - 1
        originY: corner.atBottom ? corner.screenH - Theme.sideWidth + 1 - corner.size : Theme.barHeight - 1
        screenW: corner.screenW
        screenH: corner.screenH
      }
      PathSvg {
        readonly property real k: corner.size * 0.42
        path: "M " + corner.pt(0, 0) + " L " + corner.pt(corner.size, 0)
          + " C " + corner.pt(k, 0) + " " + corner.pt(0, k) + " " + corner.pt(0, corner.size) + " Z"
      }
    }
    ShapePath {
      strokeWidth: 1
      strokeColor: Theme.line
      fillColor: "transparent"
      PathSvg {
        readonly property real k: corner.size * 0.42
        path: "M " + corner.pt(corner.size, 0.5)
          + " C " + corner.pt(k, 0.5) + " " + corner.pt(0.5, k) + " " + corner.pt(0.5, corner.size)
      }
    }
  }
}
