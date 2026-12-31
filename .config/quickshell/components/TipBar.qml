import QtQuick
import ".."

// Batang nilai 0..100 di tooltip
Item {
  id: root
  property real value: 0
  property color tint: Theme.accent
  width: parent ? parent.width : 0
  implicitHeight: 16
  height: 16
  Rectangle {
    width: parent.width
    height: 6
    radius: 3
    color: Theme.track
    Rectangle {
      width: Math.max(parent.height, parent.width * Math.max(0, Math.min(100, root.value)) / 100)
      height: parent.height
      radius: 3
      color: root.tint
      visible: root.value > 0
    }
  }
}
