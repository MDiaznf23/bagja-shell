import QtQuick
import ".."

// Kerangka semua tooltip bar: ikon bulat, judul, keterangan, lalu isi
Item {
  id: tip
  property bool open: false
  property real screenW: 1920
  property real screenH: 1080
  property real tooltipStart: 0
  property real tooltipEnd: 1

  property url icon
  property string title
  property string subtitle
  property string figure: ""      // angka besar di kanan, boleh kosong
  property bool lit: true         // ikon menyala dengan warna aksen
  default property alias content: body.data

  implicitWidth: 280
  implicitHeight: body.y + body.implicitHeight + 18

  AttachedPanel {
    anchors.fill: parent
    side: "top"
    open: tip.open
    duration: 220
    ear: 14
    radius: 18
    originX: tip.tooltipStart * tip.screenW + 14
    originY: Theme.barHeight - 1
    screenW: tip.screenW
    screenH: tip.screenH

    Rectangle {
      id: badge
      x: 18; y: 10
      width: 40; height: 40; radius: 20
      color: tip.lit ? Theme.accent : Qt.alpha(Theme.text, 0.10)
      SvgIcon {
        anchors.centerIn: parent
        source: tip.icon
        size: 20
        color: tip.lit ? Theme.accentText : Theme.text
      }
    }
    Column {
      anchors { left: badge.right; leftMargin: 12; right: figureText.left; rightMargin: 8; verticalCenter: badge.verticalCenter }
      Text {
        width: parent.width
        elide: Text.ElideRight
        text: tip.title
        color: Theme.text
        font.family: Theme.font
        font.pixelSize: 14
        font.weight: Font.DemiBold
      }
      Text {
        width: parent.width
        elide: Text.ElideRight
        text: tip.subtitle
        color: Theme.textMuted
        font.family: Theme.font
        font.pixelSize: 12
      }
    }
    Text {
      id: figureText
      anchors { right: parent.right; rightMargin: 18; verticalCenter: badge.verticalCenter }
      text: tip.figure
      color: Theme.text
      font.family: Theme.font
      font.pixelSize: 26
      font.weight: Font.DemiBold
    }

    Column {
      id: body
      x: 18; y: 62
      width: parent.width - 36
    }
  }
}
