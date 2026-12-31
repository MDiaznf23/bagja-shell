import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../services"
import "../components"
import ".."

PanelWindow {
  id: notifWindow
  
  required property var notificationServer

  // Terbaru di atas
  readonly property var entries: {
    var list = [], all = notificationServer.notifications
    for (var i = all.length - 1; i >= 0; i--)
      if (all[i] && all[i].appName !== undefined)
        list.push(Object.assign({ source: all[i] }, notificationServer.present(all[i], now)))
    return list
  }
  readonly property bool hasTimed: entries.some(e => !e.critical)
  property bool expanded: false
  property double now: Date.now()
  property real remaining: 1
  
  property bool shouldAnimate: false
  property bool isHiding: false
  property bool isHovering: false
  property bool dndActive: false 

  property bool blockingPanelOpen: false
  property bool shiftDownPanelOpen: false
  property bool osdOpen: false

  // Pindah ke kanan bawah kalau tempatnya di atas dipakai panel, dan bergeser ke
  // kiri kalau pojok itu dipakai OSD volume. Setelah pindah, tetap di sana sampai
  // notifikasinya hilang, supaya tidak melompat-lompat.
  property bool atBottom: false
  property bool besideOsd: false
  readonly property real shift: besideOsd ? 116 + Theme.ear : 0

  function settle() {
    var bottom = shiftDownPanelOpen || (visible && atBottom)
    var beside = bottom && (osdOpen || (visible && besideOsd))
    if (bottom === atBottom && beside === besideOsd) return
    atBottom = bottom
    besideOsd = beside
    if (visible) {
      shouldAnimate = false
      showTimer.restart()
    }
  }

  anchors {
    top: !atBottom
    bottom: atBottom
    right: true
  }
  
  margins {
    top: atBottom ? 0 : Theme.barHeight - 1
    bottom: atBottom ? Theme.sideWidth - 1 : 0
    right: Theme.sideWidth - 1 + shift
  }
  
  property bool panelVisible: false
  visible: (notificationServer.notifications.length > 0 || isHiding) && !dndActive && !blockingPanelOpen
  
  // Sisi yang menempel ke bezel mendapat jarak lebih kecil, karena bezelnya sendiri
  // sudah menambah jarak
  readonly property int padAbove: atBottom ? 18 : 10
  readonly property int padBelow: atBottom ? 8 : 18

  implicitWidth: 330 + Theme.ear * (besideOsd ? 2 : 1)
  implicitHeight: contentColumn.implicitHeight + padAbove + padBelow + Theme.ear
  
  color: "transparent"
  
  exclusionMode: ExclusionMode.Ignore
  
  // Panel memakai lapisan Overlay; notifikasi harus di atasnya supaya bisa diklik
  WlrLayershell.layer: atBottom ? WlrLayer.Overlay : WlrLayer.Top

  onShiftDownPanelOpenChanged: settle()
  onOsdOpenChanged: settle()
  
  onVisibleChanged: {
    if (visible && notificationServer.notifications.length > 0) {
      isHiding = false
      shouldAnimate = false
      showTimer.start()
      countdown.restart()
    } else if (!visible) {
      countdown.stop()
      isHiding = false
      shouldAnimate = false
      isHovering = false
      expanded = false
      settle()
    }
  }

  Timer {
    interval: 30000
    running: notifWindow.visible
    repeat: true
    onTriggered: notifWindow.now = Date.now()
  }

  function timeUp() {
    // Yang penting tetap tampil sampai ditutup sendiri
    if (entries.some(e => e.critical)) {
      notificationServer.clearNormal()
      return
    }
    if (notificationServer.notifications.length > 0) {
      isHiding = true
      shouldAnimate = false
      clearTimer.start()
    }
  }

  // Sisa waktu, digambar sebagai garis tipis. Berhenti selama disorot.
  NumberAnimation {
    id: countdown
    target: notifWindow
    property: "remaining"
    from: 1
    to: 0
    duration: 5000
    onFinished: notifWindow.timeUp()
  }

  Timer {
    id: showTimer
    interval: 50
    onTriggered: {
      shouldAnimate = true
    }
  }
  
  Timer {
    id: clearTimer
    interval: 350
    onTriggered: {
      notificationServer.clearAll()
      isHiding = false
    }
  }
  
  Connections {
    target: notificationServer
    function onNotificationsChanged() {
      if (notificationServer.notifications.length > 0) {
        if (isHiding) {
          clearTimer.stop()
          isHiding = false
          shouldAnimate = true
        }
        now = Date.now()
        if (notifWindow.visible) {
          countdown.restart()
          if (isHovering) countdown.pause()
        }
      } else {
        isHiding = false
      }
    }
  }

  HoverHandler {
    id: hoverHandler
    onHoveredChanged: {
      notifWindow.isHovering = hovered
      if (!countdown.running) return
      if (hovered) countdown.pause()
      else countdown.resume()
    }
  }

  AttachedPanel {
    id: mainRect
    side: notifWindow.besideOsd ? "bottom" : notifWindow.atBottom ? "bottomRight" : "topRight"
    open: notifWindow.shouldAnimate
    x: Theme.ear
    y: notifWindow.atBottom ? Theme.ear : 0
    width: 330
    height: contentColumn.implicitHeight + notifWindow.padAbove + notifWindow.padBelow
    originX: screenW - Theme.sideWidth + 1 - width - (notifWindow.besideOsd ? notifWindow.shift + Theme.ear : 0)
    originY: notifWindow.atBottom ? screenH - Theme.sideWidth + 1 - height : Theme.barHeight - 1
    screenW: notifWindow.screen ? notifWindow.screen.width : 1920
    screenH: notifWindow.screen ? notifWindow.screen.height : 1080

    Column {
      id: contentColumn
      x: Theme.pad
      y: notifWindow.padAbove
      width: parent.width - x - (notifWindow.besideOsd ? Theme.pad : Theme.padBar)
      spacing: 12

      Repeater {
        model: notifWindow.expanded ? notifWindow.entries.slice(0, 4) : notifWindow.entries.slice(0, 1)

        Column {
          id: line
          required property var modelData
          required property int index
          width: contentColumn.width
          spacing: 12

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
            onDismissClicked: line.modelData.source.dismiss()
            onActionClicked: action => action.invoke()
            onOpened: {
              var actions = line.modelData.source.actions
              for (var i = 0; actions && i < actions.length; i++)
                if (actions[i].identifier === "default") { actions[i].invoke(); return }
            }
          }
        }
      }

      MoreRow {
        readonly property int count: notifWindow.entries.length - 1
        visible: count > 0
        width: parent.width
        entries: notifWindow.expanded ? [] : notifWindow.entries.slice(1)
        label: notifWindow.expanded ? "Show less" : count + (count === 1 ? " more notification" : " more notifications")
        expanded: notifWindow.expanded
        onClicked: notifWindow.expanded = !notifWindow.expanded
      }

      Rectangle {
        visible: notifWindow.hasTimed
        width: parent.width
        height: 2
        radius: 1
        color: Theme.line

        Rectangle {
          width: parent.width * notifWindow.remaining
          height: 2
          radius: 1
          color: Theme.accent
        }
      }
    }
  }
}
