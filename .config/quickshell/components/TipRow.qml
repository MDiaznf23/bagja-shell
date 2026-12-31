import QtQuick
import ".."

// Satu baris keterangan di tooltip
Item {
  id: root
  property string name
  property string value
  width: parent ? parent.width : 0
  implicitHeight: visible ? 28 : 0
  height: implicitHeight
  Text {
    id: label
    anchors.verticalCenter: parent.verticalCenter
    text: root.name
    color: Theme.textMuted
    font.family: Theme.font
    font.pixelSize: 12
  }
  Text {
    anchors { left: label.right; leftMargin: 12; right: parent.right; verticalCenter: parent.verticalCenter }
    horizontalAlignment: Text.AlignRight
    elide: Text.ElideRight
    text: root.value
    color: Theme.text
    font.family: Theme.font
    font.pixelSize: 12
    font.weight: Font.Medium
  }
}
