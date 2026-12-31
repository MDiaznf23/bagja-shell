import QtQuick
import "../services"
import ".."

// Satu kotak pengaturan cepat: ikon bulat, nama, dan keadaannya sekarang
Rectangle {
  id: root
  property string icon
  property string label
  property string status
  property bool active: false
  signal clicked()

  implicitHeight: 60
  radius: Theme.radiusCard
  color: area.containsMouse ? Theme.cardHover : Theme.card
  scale: area.pressed ? 0.98 : 1
  Behavior on color { ColorAnimation { duration: Theme.durFast } }
  Behavior on scale { NumberAnimation { duration: Theme.durFast } }

  Rectangle {
    id: badge
    x: 12
    anchors.verticalCenter: parent.verticalCenter
    width: 36; height: 36; radius: 18
    color: root.active ? Theme.accent : Qt.alpha(Theme.text, 0.10)
    Behavior on color { ColorAnimation { duration: Theme.durFast } }
    SvgIcon {
      anchors.centerIn: parent
      source: Icons.url(root.icon)
      size: 18
      color: root.active ? Theme.accentText : Theme.text
    }
  }

  Column {
    anchors { left: badge.right; right: parent.right; leftMargin: 11; rightMargin: 10; verticalCenter: parent.verticalCenter }
    Text {
      width: parent.width
      elide: Text.ElideRight
      text: root.label
      color: Theme.text
      font.family: Theme.font
      font.pixelSize: 13
      font.weight: Font.DemiBold
    }
    Text {
      width: parent.width
      elide: Text.ElideRight
      text: root.status
      color: Theme.textMuted
      font.family: Theme.font
      font.pixelSize: 11
    }
  }

  MouseArea {
    id: area
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.clicked()
  }
}
