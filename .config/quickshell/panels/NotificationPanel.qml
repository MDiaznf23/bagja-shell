import QtQuick
import Quickshell
import Quickshell.Wayland
import "../services"
import "../components"
import ".."

PanelWindow {
  id: root

  property bool isShowing: false
  property var notifServer
  property bool dndActive: false
  property var openGroups: ({})
  property double now: Date.now()

  signal requestClose()
  signal dndToggled()

  anchors { top: true; bottom: true; left: true; right: true }
  margins { top: Theme.barHeight - 1 }

  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

  readonly property var history: notifServer ? notifServer.history : []

  // [{ name: "Today", groups: [{ key, items: [...] }] }], yang terbaru di atas
  readonly property var sections: {
    var out = []
    for (var i = 0; i < history.length; i++) {
      var item = history[i]
      var day = notifServer.dayName(item.timestamp, now)
      var section = out.find(s => s.name === day)
      if (!section) { section = { name: day, groups: [] }; out.push(section) }
      // Pesan dari notify-send tidak punya nama aplikasi, jadi dipisah per judul
      var app = item.appName && item.appName !== "notify-send" ? item.appName : item.summary
      var key = day + "/" + app
      var group = section.groups.find(g => g.key === key)
      if (!group) { group = { key: key, items: [] }; section.groups.push(group) }
      group.items.push(notifServer.describe(item, now))
    }
    return out
  }

  Timer {
    id: showTimer
    interval: 16
    onTriggered: root.isShowing = true
  }

  Timer {
    interval: 30000
    running: root.visible
    repeat: true
    onTriggered: root.now = Date.now()
  }

  onHistoryChanged: now = Date.now()
  onVisibleChanged: {
    isShowing = false
    if (visible) {
      now = Date.now()
      openGroups = {}
      list.contentY = 0
      showTimer.start()
    }
  }

  // Klik di area mana pun di luar panel -> minta tutup
  MouseArea {
    anchors.fill: parent
    onClicked: root.requestClose()
  }

  AttachedPanel {
    id: mainRect
    side: "topRight"
    open: root.isShowing
    anchors.top: parent.top
    anchors.right: parent.right
    anchors.rightMargin: Theme.sideWidth - 1
    originX: x
    originY: Theme.barHeight - 1
    screenW: root.width
    screenH: root.height + Theme.barHeight - 1
    width: 340
    height: root.sections.length === 0 ? 220
      : Math.min(content.implicitHeight + list.y + Theme.pad, 480, root.height - 90)

    Behavior on height {
      enabled: root.isShowing
      NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
    }

    Item {
      id: header
      x: Theme.pad
      y: Theme.padTop
      width: parent.width - Theme.pad - Theme.padBar
      height: 28

      Text {
        anchors.verticalCenter: parent.verticalCenter
        text: "Notifications"
        color: Theme.text
        font.family: Theme.font
        font.pixelSize: 15
        font.weight: Font.DemiBold
      }

      Row {
        anchors.right: parent.right
        spacing: 6

        Rectangle {
          width: 28
          height: 28
          radius: 14
          color: root.dndActive ? Theme.accent : dndArea.containsMouse ? Theme.cardHover : Theme.card

          SvgIcon {
            anchors.centerIn: parent
            size: 14
            source: Icons.url(root.dndActive ? "bell-off" : "bell")
            color: root.dndActive ? Theme.accentText : Theme.textMuted
          }

          MouseArea {
            id: dndArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.dndToggled()
          }
        }

        Rectangle {
          visible: root.sections.length > 0
          width: clearText.implicitWidth + 24
          height: 28
          radius: 14
          color: clearArea.containsMouse ? Theme.cardHover : Theme.card

          Text {
            id: clearText
            anchors.centerIn: parent
            text: "Clear all"
            color: Theme.text
            font.family: Theme.font
            font.pixelSize: 12
          }

          MouseArea {
            id: clearArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.notifServer.clearAllWithHistory()
          }
        }
      }
    }

    // Saat kosong
    Column {
      visible: root.sections.length === 0
      anchors.horizontalCenter: header.horizontalCenter
      y: 66
      spacing: 4

      Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        width: 52
        height: 52
        radius: 26
        color: Theme.card

        SvgIcon {
          anchors.centerIn: parent
          size: 22
          source: Icons.url("bell")
          color: Theme.accent
        }
      }

      Item { width: 1; height: 4 }

      Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: "All caught up"
        color: Theme.text
        font.family: Theme.font
        font.pixelSize: 13
        font.weight: Font.DemiBold
      }

      Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: "New notifications will show up here"
        color: Theme.textMuted
        font.family: Theme.font
        font.pixelSize: 12
      }
    }

    Flickable {
      id: list
      visible: root.sections.length > 0
      x: Theme.pad
      y: header.y + header.height + 8
      width: header.width
      height: parent.height - y - Theme.pad
      contentHeight: content.implicitHeight
      boundsBehavior: Flickable.StopAtBounds
      clip: true

      Column {
        id: content
        width: list.width
        spacing: 8

        Repeater {
          model: root.sections

          Column {
            id: section
            required property var modelData
            width: content.width
            spacing: 8

            Text {
              topPadding: 4
              text: section.modelData.name
              color: Theme.textMuted
              font.family: Theme.font
              font.pixelSize: 11
              font.weight: Font.Medium
            }

            Repeater {
              model: section.modelData.groups

              Rectangle {
                id: group
                required property var modelData
                readonly property var items: modelData.items
                readonly property bool expanded: root.openGroups[modelData.key] === true

                width: section.width
                height: body.implicitHeight + 24
                radius: Theme.radiusCard
                color: Theme.card

                Column {
                  id: body
                  x: 12
                  y: 12
                  width: parent.width - 24
                  spacing: 10

                  Repeater {
                    model: group.expanded ? group.items : group.items.slice(0, 1)

                    Column {
                      id: line
                      required property var modelData
                      required property int index
                      width: body.width
                      spacing: 10

                      Rectangle {
                        visible: line.index > 0
                        width: parent.width
                        height: 1
                        color: Theme.line
                      }

                      NotificationRow {
                        width: parent.width
                        height: implicitHeight
                        entry: line.modelData
                        showIcon: line.index === 0
                        onDismissClicked: root.notifServer.removeEntry(line.modelData.uid)
                      }
                    }
                  }

                  MoreRow {
                    visible: group.items.length > 1
                    width: parent.width
                    label: group.expanded ? "Show less" : (group.items.length - 1) + " more"
                    expanded: group.expanded
                    onClicked: {
                      var next = Object.assign({}, root.openGroups)
                      next[group.modelData.key] = !group.expanded
                      root.openGroups = next
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  }
}
