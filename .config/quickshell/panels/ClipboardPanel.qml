import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../services"
import "../components"
import ".."

PanelWindow {
  id: root

  implicitWidth: 320
  implicitHeight: 420

  property bool isShowing: false
  property var clipItems: []

  // Load list 
  onVisibleChanged: {
    if (visible) {
      isShowing = false
      showTimer.start()
      listProcess.running = true
    } else {
      isShowing = false
    }
  }

  Timer {
    id: showTimer
    interval: 16
    onTriggered: root.isShowing = true
  }

  // Reload 
  Timer {
    id: autoReloadTimer
    interval: 2000
    repeat: true
    running: root.visible
    onTriggered: listProcess.running = true
  }

  Process {
    id: listProcess
    command: [Quickshell.shellDir + "/scripts/clipboard.sh", "list"]
    stdout: StdioCollector {
      onStreamFinished: {
        var lines = text.trim().split("\n")
        var result = []
        for (var i = 0; i < lines.length; i++) {
          if (lines[i].trim() === "") continue
          var tab = lines[i].indexOf("\t")
          if (tab === -1) continue
          var id = lines[i].substring(0, tab)
          var preview = lines[i].substring(tab + 1)
          result.push({ id: id, preview: preview })
        }
        root.clipItems = result
      }
    }
  } 

  Process {
    id: copyProcess
    property string itemId: ""
    property string itemText: ""
    property bool shouldClose: false  
    command: [Quickshell.shellDir + "/scripts/clipboard.sh", "decode", itemId, itemText]
    onRunningChanged: {
      if (!running && shouldClose) {  
        shouldClose = false
        root.requestClose()
      }
    }
  }

  Process {
    id: deleteProcess
    property string itemId: ""
    property string itemText: ""
    command: [Quickshell.shellDir + "/scripts/clipboard.sh", "delete", itemId, itemText]
    onRunningChanged: {
      if (!running) listProcess.running = true
    }
  }

  Process {
    id: wipeProcess
    command: [Quickshell.shellDir + "/scripts/clipboard.sh", "wipe"]
    onRunningChanged: {
      if (!running) {
        root.clipItems = []
        reloadAfterWipeTimer.start()
      }
    }
  }

  Timer {
    id: reloadAfterWipeTimer
    interval: 500
    onTriggered: listProcess.running = true
  }

  anchors {
    top: true
    bottom: true
    left: true
    right: true
  }

  margins {
    top: Theme.barHeight - 1
  }

  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

  signal requestClose()

  // Klik di area mana pun di luar panel -> minta tutup
  MouseArea {
    anchors.fill: parent
    onClicked: root.requestClose()
  }

  AttachedPanel {
    id: mainRect
    side: "topRight"
    open: root.isShowing
    originX: x
    originY: Theme.barHeight - 1
    screenW: root.width
    screenH: root.height + Theme.barHeight - 1
    width: root.implicitWidth
    height: root.implicitHeight
    anchors.top: parent.top
    anchors.right: parent.right
    anchors.rightMargin: Theme.sideWidth - 1

    Item {
      anchors.fill: parent

      ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: Theme.pad
        anchors.rightMargin: Theme.padBar
        anchors.topMargin: Theme.padTop
        anchors.bottomMargin: Theme.pad
        spacing: 10

        // Header
        RowLayout {
          Layout.fillWidth: true

          Row {
            spacing: 6
            Layout.fillWidth: true

            Text {
              font.family: Theme.font
              text: "Clipboard"
              color: Colors.text_variant1
              font.pixelSize: 14
              font.bold: true
              anchors.verticalCenter: parent.verticalCenter
            }
          }

          // Clear all
          Rectangle {
            width: 20; height: 20
            color: clearArea.containsMouse
              ? Colors.action_btn_hovered
              : "transparent"
            radius: 4

            Text {
              anchors.centerIn: parent
              text: "󰃢"
              color: Colors.text
              font.pixelSize: 13
              font.family: Theme.iconFont
            }

            MouseArea {
              id: clearArea
              anchors.fill: parent
              hoverEnabled: true
              onClicked: wipeProcess.running = true
            }
          }

          // Close
          Rectangle {
            width: 20; height: 20
            color: closeArea.containsMouse
              ? Colors.close_btn_hovered
              : "transparent"
            radius: 4

            Text {
              font.family: Theme.font
              anchors.centerIn: parent
              text: "✕"
              color: Colors.close_btn_icon
              font.pixelSize: 12
            }

            MouseArea {
              id: closeArea
              anchors.fill: parent
              hoverEnabled: true
              onClicked: root.requestClose()
            }
          }
        }

        // Divider
        Rectangle {
          Layout.fillWidth: true
          height: 1
          color: Colors.divider
        }

        // List
        ListView {
          id: clipList
          Layout.fillWidth: true
          Layout.fillHeight: true
          clip: true
          spacing: 6

          model: root.clipItems

          Text {
            font.family: Theme.font
            anchors.centerIn: parent
            text: listProcess.running ? "Loading..." : "Clipboard kosong"
            color: Colors.text
            font.pixelSize: 12
            visible: clipList.count === 0
          }

          delegate: Rectangle {
            id: clipItem
            required property var modelData
            required property int index

            width: clipList.width
            height: 44
            color: itemArea.containsMouse ? Colors.clipboard_item_hovered : Colors.clipboard_item_bg
            radius: 6

            Behavior on color { ColorAnimation { duration: 100 } }

            MouseArea {
              id: itemArea
              anchors.fill: parent
              hoverEnabled: true
              onClicked: (mouse) => {
                if (mouse.x > (width - 36)) {
                  deleteProcess.itemId = clipItem.modelData.id
                  deleteProcess.itemText = clipItem.modelData.preview
                  deleteProcess.running = true
                } else {
                  copyProcess.shouldClose = true
                  copyProcess.itemId = clipItem.modelData.id
                  copyProcess.itemText = clipItem.modelData.preview
                  copyProcess.running = true
                }
              }
            }

            RowLayout {
              anchors.fill: parent
              anchors.leftMargin: 10
              anchors.rightMargin: 10
              spacing: 8

              Text {
                font.family: Theme.font
                text: clipItem.modelData.preview
                color: Colors.clipboard_item_text
                font.pixelSize: 11
                elide: Text.ElideRight
                Layout.fillWidth: true
              }

              // Copy icon
              Rectangle {
                width: 26; height: 20
                radius: 10
                property bool isHovered: itemArea.containsMouse && 
                  itemArea.mouseX <= (clipItem.width - 36)
                color: isHovered ? Colors.clipboard_copy_hovered : "transparent"
                Behavior on color { ColorAnimation { duration: 100 } }

                Text {
                  anchors.centerIn: parent
                  text: "󰆏"
                  color: parent.isHovered ? Colors.clipboard_copy_icon : Colors.clipboard_copy_icon_normal
                  font.pixelSize: 12
                  font.family: Theme.iconFont
                }
              }

              // Delete button 
              Rectangle {
                id: deleteRect
                width: 20; height: 20
                radius: 10
                property bool isHovered: itemArea.containsMouse && 
                  itemArea.mouseX > (clipItem.width - 36)
                color: isHovered ? Colors.clipboard_delete_hovered : "transparent"
                Behavior on color { ColorAnimation { duration: 100 } }

                Text {
                  anchors.centerIn: parent
                  text: "󰅖"
                  color: deleteRect.isHovered ? Colors.error_on : Colors.clipboard_delete_icon_normal
                  font.pixelSize: 11
                  font.family: Theme.iconFont
                }
              }
            }
          }
        }
      }

    }

  }
}
