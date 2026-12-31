import QtQuick
import ".."

// Kartu dasar tab System: judul, angka besar, keterangan
Rectangle {
  id: root
  property string title
  property string value
  property string note
  property color tint: Theme.text
  property int big: 34
  default property alias extra: slot.data

  radius: Theme.radiusCard
  color: Theme.card
  clip: true

  Text {
    x: 18; y: 15
    text: root.title
    color: Theme.textMuted
    font.family: Theme.font
    font.pixelSize: 13
    font.weight: Font.Medium
  }
  Text {
    anchors { right: parent.right; rightMargin: 18 }
    y: 15
    text: root.note
    color: Theme.textMuted
    font.family: Theme.font
    font.pixelSize: 13
  }
  Text {
    id: number
    x: 18; y: 34
    text: root.value
    color: root.tint
    font.family: Theme.font
    font.pixelSize: root.big
    font.weight: Font.DemiBold
  }
  Item {
    id: slot
    anchors { left: parent.left; right: parent.right; top: number.bottom; bottom: parent.bottom }
  }
}
