import QtQuick
import "../services"
import ".."

// Satu notifikasi. Ikon dan blok teks diratakan pada garis tengah yang sama.
// Tombol memakai lebar penuh, jadi tidak ada ruang kosong di bawah ikon.
Item {
  id: root

  property var entry: ({})
  property int bodyLines: 2
  property bool showIcon: true

  signal dismissClicked()
  signal opened()
  signal actionClicked(var action)

  readonly property var actions: entry.actions || []
  readonly property real textX: showIcon ? icon.width + 12 : 0

  implicitHeight: head.height + (buttons.visible ? buttons.height + 12 : 0)

  HoverHandler { id: hover }

  Item {
    id: head
    width: parent.width
    height: Math.max(root.showIcon ? icon.height : 0, words.height)

    MouseArea {
      anchors.fill: parent
      cursorShape: root.entry.canOpen ? Qt.PointingHandCursor : Qt.ArrowCursor
      onClicked: root.opened()
    }

    NotificationIcon {
      id: icon
      visible: root.showIcon
      anchors.verticalCenter: parent.verticalCenter
      entry: root.entry
    }

    Column {
      id: words
      anchors.verticalCenter: parent.verticalCenter
      x: root.textX
      width: parent.width - x
      spacing: 1

      Item {
        width: parent.width
        height: title.implicitHeight

        Text {
          id: title
          width: parent.width - Math.max(20, time.implicitWidth) - 10
          text: root.entry.title || root.entry.app || "Notification"
          textFormat: Text.PlainText
          elide: Text.ElideRight
          color: Theme.text
          font.family: Theme.font
          font.pixelSize: 13
          font.weight: Font.DemiBold
        }

        Text {
          id: time
          anchors.right: parent.right
          anchors.baseline: title.baseline
          visible: !hover.hovered
          text: root.entry.time || ""
          color: Theme.textFaint
          font.family: Theme.font
          font.pixelSize: 11
        }
      }

      Text {
        width: parent.width
        visible: text !== ""
        text: root.entry.body || ""
        wrapMode: Text.Wrap
        maximumLineCount: root.bodyLines
        elide: Text.ElideRight
        color: Theme.textMuted
        font.family: Theme.font
        font.pixelSize: 12
      }
    }

    // Menggantikan jam saat disorot
    Rectangle {
      visible: hover.hovered
      anchors.right: parent.right
      y: words.y + (title.height - height) / 2
      width: 20
      height: 20
      radius: 10
      color: closeArea.containsMouse ? Theme.cardHover : Theme.track

      SvgIcon {
        anchors.centerIn: parent
        size: 11
        source: Icons.url("x")
        color: Theme.text
      }

      MouseArea {
        id: closeArea
        anchors.fill: parent
        anchors.margins: -4
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.dismissClicked()
      }
    }
  }

  Row {
    id: buttons
    visible: root.actions.length > 0
    anchors.top: head.bottom
    anchors.topMargin: 12
    width: parent.width
    height: 30
    spacing: 8

    Repeater {
      model: root.actions

      Rectangle {
        id: button
        required property var modelData
        required property int index

        width: (buttons.width - buttons.spacing * (root.actions.length - 1)) / root.actions.length
        height: buttons.height
        radius: height / 2
        color: index > 0 ? (buttonArea.containsMouse ? Theme.cardHover : Theme.track)
          : root.entry.critical ? Colors.error : Theme.accent
        opacity: index === 0 && buttonArea.containsMouse ? 0.88 : 1

        Text {
          anchors.centerIn: parent
          width: Math.min(implicitWidth, parent.width - 20)
          text: button.modelData.text
          textFormat: Text.PlainText
          elide: Text.ElideRight
          color: button.index === 0 ? Theme.accentText : Theme.text
          font.family: Theme.font
          font.pixelSize: 12
          font.weight: Font.DemiBold
        }

        MouseArea {
          id: buttonArea
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onClicked: root.actionClicked(button.modelData)
        }
      }
    }
  }
}
