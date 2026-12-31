import QtQuick
import "../services"
import ".."

Rectangle {
  id: btn
  property string icon
  property bool primary: false
  signal clicked()
  implicitWidth: primary ? 44 : 32
  implicitHeight: implicitWidth
  radius: implicitWidth / 2
  color: primary ? Theme.accent : btnArea.containsMouse ? Theme.cardHover : Theme.card
  scale: btnArea.pressed ? 0.94 : 1
  Behavior on scale { NumberAnimation { duration: Theme.durFast } }
  SvgIcon {
    anchors.centerIn: parent
    source: Icons.url(btn.icon)
    size: btn.primary ? 18 : 15
    color: btn.primary ? Theme.accentText : Theme.text
  }
  MouseArea {
    id: btnArea
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: btn.clicked()
  }
}
