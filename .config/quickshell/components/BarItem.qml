import QtQuick
import ".."

// Satu tombol di bar atas. Semua ikon dan teks bar memakai ukuran yang sama.
Rectangle {
  id: root
  property url icon
  property url backIcon   // bentuk penuh yang redup di belakang ikon (sinyal wifi)
  property string label: ""
  property bool interactive: true
  readonly property bool hovered: area.containsMouse
  signal clicked()

  implicitWidth: content.implicitWidth + 14
  implicitHeight: 24
  radius: 12
  color: interactive && area.containsMouse ? Theme.card : "transparent"
  Behavior on color { ColorAnimation { duration: Theme.durFast } }

  Row {
    id: content
    anchors.centerIn: parent
    spacing: 6
    Item {
      width: Theme.barIcon
      height: Theme.barIcon
      anchors.verticalCenter: parent.verticalCenter
      SvgIcon {
        visible: root.backIcon.toString() !== ""
        source: root.backIcon
        size: Theme.barIcon
        color: Theme.text
        opacity: 0.35
      }
      SvgIcon {
        source: root.icon
        size: Theme.barIcon
        color: Theme.text
      }
    }
    Text {
      anchors.verticalCenter: parent.verticalCenter
      visible: root.label !== ""
      text: root.label
      color: Theme.text
      font.family: Theme.font
      font.pixelSize: Theme.barText
      font.weight: Font.Medium
    }
  }

  MouseArea {
    id: area
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: root.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
    onClicked: root.clicked()
  }
}
