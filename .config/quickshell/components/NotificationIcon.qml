import QtQuick
import "../services"
import ".."

// Ikon aplikasi. Kalau notifikasinya membawa gambar (misalnya foto pengirim),
// gambar itu yang tampil, dengan lencana kecil aplikasinya.
Item {
  id: root

  property var entry: ({})
  property real size: 44
  property bool plain: false      // versi kecil untuk baris ringkasan

  readonly property bool critical: entry.critical === true
  readonly property bool hasImage: !plain && !!entry.image && picture.ready
  readonly property bool hasIcon: !!entry.icon

  width: size
  height: size

  Rectangle {
    anchors.fill: parent
    visible: !root.hasImage
    radius: root.plain ? width / 2 : Theme.radiusItem
    color: root.plain ? Theme.base : root.critical ? Qt.alpha(Colors.error, 0.20) : Theme.card
    border.width: root.plain ? 1 : 0
    border.color: Theme.line

    Image {
      anchors.centerIn: parent
      width: Math.round(root.size * (root.plain ? 0.6 : 0.58))
      height: width
      visible: root.hasIcon
      source: root.entry.icon || ""
      sourceSize: Qt.size(width * 2, height * 2)
      fillMode: Image.PreserveAspectFit
      asynchronous: true
      mipmap: true
    }

    SvgIcon {
      anchors.centerIn: parent
      visible: !root.hasIcon
      size: Math.round(root.size * 0.5)
      source: Icons.url(root.entry.glyph || "bell")
      color: root.critical ? Colors.error : Theme.accent
    }
  }

  RoundImage {
    id: picture
    anchors.fill: parent
    visible: root.hasImage
    source: root.plain ? "" : root.entry.image || ""
    radius: root.entry.person ? width / 2 : Theme.radiusItem
  }

  Rectangle {
    visible: root.hasImage && root.hasIcon
    x: root.size - 15
    y: root.size - 15
    width: 18
    height: 18
    radius: 9
    color: Theme.base

    Image {
      anchors.centerIn: parent
      width: 13
      height: 13
      source: root.entry.icon || ""
      sourceSize: Qt.size(26, 26)
      fillMode: Image.PreserveAspectFit
      asynchronous: true
      mipmap: true
    }
  }
}
