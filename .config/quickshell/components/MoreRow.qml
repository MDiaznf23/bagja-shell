import QtQuick
import "../services"
import ".."

// Baris ringkasan: "2 more notifications" dengan ikon aplikasinya
Rectangle {
  id: root

  property var entries: []
  property string label: ""
  property bool expanded: false

  signal clicked()

  height: 34
  radius: Theme.radiusItem
  color: area.containsMouse ? Theme.cardHover : Theme.card
  Behavior on color { ColorAnimation { duration: Theme.durFast } }

  Row {
    id: icons
    x: 8
    anchors.verticalCenter: parent.verticalCenter
    spacing: -6

    Repeater {
      model: root.entries.slice(0, 3)
      NotificationIcon {
        required property var modelData
        entry: modelData
        size: 22
        plain: true
      }
    }
  }

  Text {
    x: root.entries.length > 0 ? icons.x + icons.width + 10 : 12
    anchors.verticalCenter: parent.verticalCenter
    text: root.label
    color: Theme.textMuted
    font.family: Theme.font
    font.pixelSize: 12
  }

  SvgIcon {
    anchors.right: parent.right
    anchors.rightMargin: 12
    anchors.verticalCenter: parent.verticalCenter
    size: 14
    source: Icons.url("chevron-down")
    color: Theme.textMuted
    rotation: root.expanded ? 180 : 0
    Behavior on rotation { NumberAnimation { duration: Theme.durFast } }
  }

  MouseArea {
    id: area
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.clicked()
  }
}
