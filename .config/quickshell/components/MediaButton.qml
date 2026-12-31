import QtQuick
import "../services"
import ".."

Rectangle {
  id: btn
  property string icon
  property bool primary: false
  signal clicked()
  width: primary ? 46 : 38
  height: width
  radius: width / 2
  color: primary ? Theme.accent : btnArea.containsMouse ? Theme.cardHover : "transparent"
  scale: btnArea.pressed ? 0.94 : 1
  Behavior on scale { NumberAnimation { duration: Theme.durFast } }
  SvgIcon {
    anchors.centerIn: parent
    source: Icons.url(btn.icon)
    size: 18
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
