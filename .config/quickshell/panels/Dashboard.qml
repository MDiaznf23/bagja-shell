import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import "../services"
import "../components"
import ".."

PanelWindow {
  id: root

  property bool isShowing: false
  property int currentTab: 1

  signal requestClose()

  anchors { top: true; bottom: true; left: true; right: true }
  margins { top: Theme.barHeight - 1 }

  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  color: "transparent"

  Timer {
    id: showTimer
    interval: 16
    onTriggered: root.isShowing = true
  }

  onVisibleChanged: {
    isShowing = false
    if (visible) showTimer.start()
  }

  // Klik di area mana pun di luar dashboard -> minta tutup
  MouseArea {
    anchors.fill: parent
    onClicked: root.requestClose()
  }

  Process {
  id: profileProc
  running: true
  command: [Quickshell.shellDir + "/scripts/profile.sh", "json"]
  
  property var data: ({})
  
  stdout: SplitParser {
    onRead: data => {
      try {
          profileProc.data = JSON.parse(data)
      } catch(e) {}
    }
  }
}

  Timer {
    interval: 30000
    running: root.visible
    repeat: true
    triggeredOnStart: true
    onTriggered: profileProc.running = true
  }

  Process {
    id: sysinfoProc
    command: ["python3", "-u", Quickshell.shellDir + "/scripts/sys_info.py"]

    property var data: ({
      "cpu_usage": "0", "cpu_temp": "0",
      "mem_used": "0", "mem_total": "0", "mem_perc": "0",
      "disk_used": "0", "disk_total": "0", "disk_perc": "0"
    })

    stdout: SplitParser {
      onRead: data => {
        try { sysinfoProc.data = JSON.parse(data) } catch(e) {}
      }
    }
  }

  Timer {
    interval: 2000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: sysinfoProc.running = true
  }

  Process {
    id: laptopInfoProc
    running: true
    command: [Quickshell.shellDir + "/scripts/get-laptop-info.sh"]
    property var data: ({})
    stdout: SplitParser {
      onRead: data => {
        try { laptopInfoProc.data = JSON.parse(data) } catch(e) {}
      }
    }
  }

  AttachedPanel {
    id: mainRect
    side: "top"
    open: root.isShowing
    anchors.horizontalCenter: parent.horizontalCenter
    width: 680
    height: 426
    originX: x
    originY: Theme.barHeight - 1
    screenW: root.width
    screenH: root.height + Theme.barHeight - 1

    // Tab
    Row {
      id: tabBar
      anchors.horizontalCenter: parent.horizontalCenter
      y: 8
      spacing: 4

      Repeater {
        model: ["System", "Dashboard", "Profile"]
        Rectangle {
          required property string modelData
          required property int index
          readonly property bool active: root.currentTab === index
          width: tabText.implicitWidth + 32
          height: 32
          radius: 16
          color: active ? Theme.card : tabArea.containsMouse ? Theme.cardHover : "transparent"
          Behavior on color { ColorAnimation { duration: Theme.durFast } }
          Text {
            id: tabText
            anchors.centerIn: parent
            text: modelData
            color: parent.active ? Theme.accent : Theme.textMuted
            font.family: Theme.font
            font.pixelSize: 13
            font.weight: parent.active ? Font.DemiBold : Font.Normal
          }
          MouseArea {
            id: tabArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.currentTab = index
          }
        }
      }
    }

    StackLayout {
      anchors.top: tabBar.bottom
      anchors.topMargin: 14
      anchors.horizontalCenter: parent.horizontalCenter
      width: 632
      height: 348
      currentIndex: root.currentTab

      SystemView { stats: sysinfoProc.data }
      Overview { stats: sysinfoProc.data }
      ProfileView { user: profileProc.data; laptop: laptopInfoProc.data }
    }
  }
}
