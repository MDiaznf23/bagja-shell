import QtQuick
import Quickshell
import Quickshell.Wayland
import "../components"
import ".."

PanelWindow {
  id: rightBar
  anchors { top: true; bottom: true; right: true }
  implicitWidth: Theme.sideWidth
  color: "transparent"

  readonly property real screenW: screen ? screen.width : 1920
  readonly property real screenH: screen ? screen.height : 1080

  BezelFill {
    anchors.fill: parent
    originX: rightBar.screenW - width
    originY: Theme.barHeight
    screenW: rightBar.screenW
    screenH: rightBar.screenH
  }

  Rectangle {
    width: 1
    color: Theme.line
    anchors { left: parent.left; top: parent.top; bottom: parent.bottom }
    anchors.topMargin: Theme.screenRadius
    anchors.bottomMargin: Theme.sideWidth + Theme.screenRadius
  }
}
