import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../services"
import "../components"
import ".."

PanelWindow {
  id: snapshotWindow
  property bool isShowing: false
  signal requestClose()

  anchors { top: true; left: true; right: true; bottom: true }
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
  WlrLayershell.namespace: "snapshotsession"

  property string currentLayout: "dwindle"

  Process {
      id: getLayout
      command: ["bash", "-c", "hyprctl getoption general.layout | grep 'str:' | awk '{print $2}'"]
      running: false
      stdout: StdioCollector {
          waitForEnd: true
          onStreamFinished: currentLayout = text.trim()
      }
  }

  onVisibleChanged: {
    if (visible) {
      getLayout.running = false
      getLayout.running = true
      isShowing = true
      sessionNameInput.text = ""
      sessionIconInput.text = ""
      sessionNameInput.forceActiveFocus()
    }
  }

  MouseArea {
    anchors.fill: parent
    onClicked: snapshotWindow.requestClose()
  }

  Rectangle {
    id: panel
    anchors.centerIn: parent
    width: 360
    height: contentCol.implicitHeight + 40
    radius: 16
    color: "transparent"

    BezelFill {
      anchors.fill: parent
      radius: Theme.radiusPanel
      outlined: true
      originX: panel.x
      originY: panel.y
      screenW: snapshotWindow.width
      screenH: snapshotWindow.height
    }
    border.color: Colors.outline_variant
    border.width: 0

    opacity: isShowing ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

    MouseArea { anchors.fill: parent }

    ColumnLayout {
      id: contentCol
      anchors.centerIn: parent
      width: parent.width - 40
      spacing: 14

      Text {
        font.family: Theme.font
        Layout.alignment: Qt.AlignHCenter
        text: "󰉏  Snapshot Session"
        font.pixelSize: 15
        font.weight: Font.Medium
        color: Colors.text
      }

      Text {
        font.family: Theme.font
          Layout.alignment: Qt.AlignHCenter
          text: "Stay on current workspace while saving"
          font.pixelSize: 11
          color: Colors.text_variant1
      }

      // Session Name input
      Rectangle {
        Layout.fillWidth: true
        height: 40
        radius: 10
        color: Colors.snapshot_input_bg
        border.color: sessionNameInput.activeFocus ? Colors.snapshot_input_border : Colors.outline_variant
        border.width: 1
        Behavior on border.color { ColorAnimation { duration: 150 } }

        RowLayout {
          anchors.fill: parent
          anchors.leftMargin: 12
          anchors.rightMargin: 12

          Text {
            font.family: Theme.iconFont
            text: "󰑕"
            font.pixelSize: 16
            color: Colors.text_variant1
          }

          TextInput {
            font.family: Theme.font
            id: sessionNameInput
            Layout.fillWidth: true
            font.pixelSize: 13
            color: Colors.snapshot_input_text
            selectionColor: Colors.snapshot_input_selection
            selectedTextColor: Colors.snapshot_input_selected_text

            Keys.onPressed: (event) => {
              if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                sessionIconInput.forceActiveFocus()
                event.accepted = true
              } else if (event.key === Qt.Key_Escape) {
                snapshotWindow.requestClose()
                event.accepted = true
              }
            }

            Text {
              font.family: Theme.font
              visible: parent.text === ""
              text: "Session name..."
              color: Colors.snapshot_input_placeholder
              font.pixelSize: parent.font.pixelSize
            }
          }
        }
      }

      // Session Icon input
      Rectangle {
        Layout.fillWidth: true
        height: 40
        radius: 10
        color: Colors.snapshot_input_bg
        border.color: sessionIconInput.activeFocus ? Colors.snapshot_input_border : Colors.outline_variant
        border.width: 1
        Behavior on border.color { ColorAnimation { duration: 150 } }

        RowLayout {
          anchors.fill: parent
          anchors.leftMargin: 12
          anchors.rightMargin: 12

          Text {
            font.family: Theme.iconFont
            text: "󰀻"
            font.pixelSize: 16
            color: Colors.snapshot_input_icon
          }

          TextInput {
            font.family: Theme.font
            id: sessionIconInput
            Layout.fillWidth: true
            font.pixelSize: 13
            color: Colors.snapshot_input_text
            selectionColor: Colors.snapshot_input_selection
            selectedTextColor: Colors.snapshot_input_selected_text

            Keys.onPressed: (event) => {
              if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                doSnapshot()
                event.accepted = true
              } else if (event.key === Qt.Key_Escape) {
                snapshotWindow.requestClose()
                event.accepted = true
              }
            }

            Text {
              font.family: Theme.font
              visible: parent.text === ""
              text: "Icon (default: 󰘚 )"
              color: Colors.text_variant1
              font.pixelSize: parent.font.pixelSize
            }
          }
        }
      }

      Rectangle {
        Layout.fillWidth: true
        implicitHeight: warningRow.implicitHeight + 16
        radius: 8
        color: currentLayout === "dwindle"
          ? Qt.alpha(Colors.snapshot_warning_bg, 0.1)
          : Qt.alpha(Colors.snapshot_info_bg, 0.1)
        border.color: currentLayout === "dwindle"
            ? Qt.alpha(Colors.snapshot_warning_border, 0.3)
            : Qt.alpha(Colors.snapshot_info_border, 0.3)
        border.width: 1

        RowLayout {
          id: warningRow
          anchors.fill: parent
          anchors.leftMargin: 10
          anchors.rightMargin: 10
          anchors.topMargin: 8
          anchors.bottomMargin: 8

          Text {
            font.family: Theme.font
            id: warningText
            Layout.fillWidth: true
            text: currentLayout === "dwindle"
                ? "Current layout is Dwindle — all windows will be snapshotted with equal size. Switch to Master (Super+Shift+M) for custom sizing."
                : "Current layout is Master — window sizes will be snapshotted as arranged."
            font.pixelSize: 11
            color: currentLayout === "dwindle" ? Colors.snapshot_warning_text : Colors.snapshot_info_text
            wrapMode: Text.WordWrap
          }
        }
      }
      // Save button
      Rectangle {
        Layout.fillWidth: true
        height: 40
        radius: 10
        color: saveHover.containsMouse
          ? Colors.snapshot_save_hovered : Colors.snapshot_save_bg
        Behavior on color { ColorAnimation { duration: 150 } }

        Text {
          font.family: Theme.font
          anchors.centerIn: parent
          text: "󰉏  Save Session"
          font.pixelSize: 13
          font.weight: Font.Medium
          color: Theme.accentText
        }

        MouseArea {
          id: saveHover
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onClicked: doSnapshot()
        }
      }
    }
  }

  Process {
      id: snapshotProc
      running: false
      command: []
      onExited: {
          Quickshell.execDetached([
              "notify-send",
              "Session Saved",
              "Session '" + sessionNameInput.text + "' has been saved",
              "--icon=folder-saved-search",
              "--urgency=normal"
          ])
      }
  }

  function doSnapshot() {
    var name = sessionNameInput.text.trim()
    if (name === "") return

    var icon = sessionIconInput.text.trim() || "󰘚"

    snapshotProc.command = [
      "bash", Quickshell.shellDir + "/scripts/snapshot_session_gui.sh",
      name, icon
    ]
    snapshotProc.running = true
    snapshotWindow.requestClose()
  }
}
