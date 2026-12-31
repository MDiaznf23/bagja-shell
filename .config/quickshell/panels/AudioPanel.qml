import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import "../services"
import "../components"
import ".."

PanelWindow {
  id: root

  implicitWidth: 320
  implicitHeight: Math.min(contentColumn.implicitHeight + Theme.padTop + Theme.pad, 600)

  property bool isShowing: false

  Timer {
    id: showTimer
    interval: 16
    onTriggered: root.isShowing = true
  }

  onVisibleChanged: {
    if (visible) {
      isShowing = false
      showTimer.start()
    } else {
      isShowing = false
    }
  }

  anchors { top: true; bottom: true; left: true; right: true }
  margins { top: Theme.barHeight - 1 }

  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

  PwObjectTracker {
    objects: Pipewire.nodes.values
  }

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
      id: innerRect
      anchors.fill: parent

      ColumnLayout {
        id: contentColumn
        anchors.fill: parent
        anchors.leftMargin: Theme.pad
        anchors.rightMargin: Theme.padBar
        anchors.topMargin: Theme.padTop
        anchors.bottomMargin: Theme.pad
        spacing: 8

        // Header
        RowLayout {
          Layout.fillWidth: true
          Text {
            font.family: Theme.font
            text: "Audio Devices"
            color: Colors.header_title
            font.pixelSize: 14
            font.bold: true
            Layout.fillWidth: true
          }
          Rectangle {
            width: 20; height: 20
            color: closeArea.containsMouse ? Colors.close_btn_hovered : "transparent"
            radius: 4
            Text { font.family: Theme.font; anchors.centerIn: parent; text: "✕"; color: Colors.close_btn_icon; font.pixelSize: 12 }
            MouseArea {
              id: closeArea
              anchors.fill: parent
              hoverEnabled: true
              onClicked: root.requestClose()
            }
          }
        }

        Rectangle { Layout.fillWidth: true; height: 1; color: Colors.divider }

        // Output Label
        Text {
          font.family: Theme.font
          text: "Output"
          color: Colors.header_title
          font.pixelSize: 12
          font.bold: true
        }

        // Output List
        ListView {
          id: outputList
          Layout.fillWidth: true
          Layout.fillHeight: true
          Layout.preferredHeight: outputList.count * 48
          Layout.maximumHeight: 6 * 48
          clip: true
          spacing: 4
          model: Pipewire.nodes.values.filter(n => n.isSink && !n.isStream)

          ScrollBar.vertical: ScrollBar {
            policy: ScrollBar.AsNeeded
            width: 3
            contentItem: Rectangle {
              implicitWidth: 2; implicitHeight: 2; radius: 2
              color: Colors.scrollbar_thumb
              opacity: parent.pressed ? 1.0 : parent.hovered ? 0.8 : 0.5
            }
            background: Rectangle {
              implicitWidth: 2; radius: 2
              color: Colors.scrollbar_track
              opacity: 0.5
            }
          }

          delegate: Rectangle {
            required property var modelData
            width: outputList.width
            height: 44
            radius: 6
            color: (Pipewire.defaultAudioSink && modelData.id === Pipewire.defaultAudioSink.id)
            ? Colors.audio_item_active_bg
            : Colors.audio_item_inactive_bg

            RowLayout {
              anchors.fill: parent
              anchors.leftMargin: 10
              anchors.rightMargin: 10
              spacing: 8

              Text {
                font.family: Theme.iconFont
                text: "󰕾"
                color: (Pipewire.defaultAudioSink && modelData.id === Pipewire.defaultAudioSink.id)
                  ? Colors.audio_item_active_icon : Colors.audio_item_inactive_icon
                font.pixelSize: 16
              }

              Text {
                font.family: Theme.font
                text: modelData.description || modelData.name || ""
                color: Colors.audio_item_text
                font.pixelSize: 11
                elide: Text.ElideRight
                Layout.fillWidth: true
              }

              Rectangle {
                width: 40; height: 22
                radius: 11
                color: (Pipewire.defaultAudioSink && modelData.id === Pipewire.defaultAudioSink.id)
                  ? Colors.audio_toggle_active_bg : Colors.audio_toggle_inactive_bg
                Behavior on color { ColorAnimation { duration: 150 } }

                Text {
                  font.family: Theme.font
                  anchors.centerIn: parent
                  text: (Pipewire.defaultAudioSink && modelData.id === Pipewire.defaultAudioSink.id) ? "✓" : "Set"
                  color: (Pipewire.defaultAudioSink && modelData.id === Pipewire.defaultAudioSink.id)
                    ? Colors.audio_toggle_active_text : Colors.audio_toggle_inactive_text
                  font.pixelSize: 11
                  font.bold: true
                }

                MouseArea {
                  anchors.fill: parent
                  onClicked: Pipewire.preferredDefaultAudioSink = modelData
                }
              }
            }
          }
        }

        Rectangle { Layout.fillWidth: true; height: 1; color: Colors.divider }

        // Input Label
        Text {
          font.family: Theme.font
          text: "Input"
          color: Colors.header_title
          font.pixelSize: 12
          font.bold: true
        }

        // Input List
        ListView {
          id: inputList
          Layout.fillWidth: true
          Layout.fillHeight: true
          Layout.preferredHeight: inputList.count * 48
          Layout.maximumHeight: 6 * 48
          clip: true
          spacing: 4
          model: Pipewire.nodes.values.filter(n => !n.isSink && !n.isStream && n.audio !== null)

          ScrollBar.vertical: ScrollBar {
            policy: ScrollBar.AsNeeded
            width: 3
            contentItem: Rectangle {
              implicitWidth: 2; implicitHeight: 2; radius: 2
              color: Colors.scrollbar_thumb
              opacity: parent.pressed ? 1.0 : parent.hovered ? 0.8 : 0.5
            }
            background: Rectangle {
              implicitWidth: 2; radius: 2
              color: Colors.scrollbar_track
              opacity: 0.5
            }
          }

          delegate: Rectangle {
            required property var modelData
            width: inputList.width
            height: 44
            radius: 6
            color: (Pipewire.defaultAudioSource && modelData.id === Pipewire.defaultAudioSource.id)
            ? Colors.audio_item_active_bg
            : Colors.audio_item_inactive_bg

            RowLayout {
              anchors.fill: parent
              anchors.leftMargin: 10
              anchors.rightMargin: 10
              spacing: 8

              Text {
                font.family: Theme.iconFont
                text: "󰍬"
                color: (Pipewire.defaultAudioSource && modelData.id === Pipewire.defaultAudioSource.id)
                  ? Colors.audio_item_active_icon : Colors.audio_item_inactive_icon
                font.pixelSize: 16
              }

              Text {
                font.family: Theme.font
                text: modelData.description || modelData.name || ""
                color: Colors.audio_item_text
                font.pixelSize: 11
                elide: Text.ElideRight
                Layout.fillWidth: true
              }

              Rectangle {
                width: 40; height: 22
                radius: 11
                color: (Pipewire.defaultAudioSource && modelData.id === Pipewire.defaultAudioSource.id)
                  ? Colors.audio_toggle_active_bg : Colors.audio_toggle_inactive_bg
                Behavior on color { ColorAnimation { duration: 150 } }

                Text {
                  font.family: Theme.font
                  anchors.centerIn: parent
                  text: (Pipewire.defaultAudioSource && modelData.id === Pipewire.defaultAudioSource.id) ? "✓" : "Set"
                  color: (Pipewire.defaultAudioSource && modelData.id === Pipewire.defaultAudioSource.id)
                    ? Colors.audio_toggle_active_text : Colors.audio_toggle_inactive_text
                  font.pixelSize: 11
                  font.bold: true
                }

                MouseArea {
                  anchors.fill: parent
                  onClicked: Pipewire.preferredDefaultAudioSource = modelData
                }
              }
            }
          }
        }
      }

    }

  }
}
