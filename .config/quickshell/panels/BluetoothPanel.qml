import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Qt5Compat.GraphicalEffects
import Quickshell.Bluetooth
import "../services"
import "../components"
import ".."

PanelWindow {
  id: root

  implicitWidth: 320
  implicitHeight: 380

  property bool isShowing: false
  property string toastMsg: ""
  property bool isToastError: false
  property bool showToast: false

  function displayToast(msg, isError) {
    root.toastMsg = msg
    root.isToastError = isError
    root.showToast = true
    toastTimer.restart()
  }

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

        RowLayout {
          Layout.fillWidth: true

          Text {
            font.family: Theme.font
            text: "Bluetooth"
            color: Colors.header_title 
            font.pixelSize: 14
            font.bold: true
            Layout.fillWidth: true
          }

          Rectangle {
            width: 32; height: 16
            radius: 8
            color: BluetoothService.enabled ? Colors.bt_toggle_active_bg : Colors.bt_toggle_inactive_bg

            Behavior on color {
              ColorAnimation { duration: 150 }
            }

            Rectangle {
              width: 12; height: 12
              radius: 8
              color: Colors.bt_toggle_knob
              anchors.verticalCenter: parent.verticalCenter
              x: BluetoothService.enabled ? 18 : 3

              Behavior on x {
                NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
              }
            }

            MouseArea {
              anchors.fill: parent
              onClicked: BluetoothService.toggle()
            }
          }

          Rectangle {
            width: 20; height: 20
            color: closeArea.containsMouse ? Colors.close_btn_hovered : "transparent"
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

        Rectangle {
          Layout.fillWidth: true
          height: 1
          color: Colors.divider
        }

        Text {
          font.family: Theme.font
          visible: !BluetoothService.available
          text: "No adapter Bluetooth"
          color: Colors.text_variant1
          font.pixelSize: 12
          Layout.alignment: Qt.AlignHCenter
        }

        Text {
          font.family: Theme.font
          visible: BluetoothService.available && !BluetoothService.enabled
          text: "Bluetooth is off"
          color: Colors.text_variant1
          font.pixelSize: 12
          Layout.alignment: Qt.AlignHCenter
        }

        ListView {
          id: deviceList
          Layout.fillWidth: true
          Layout.fillHeight: true
          clip: true
          spacing: 6
          visible: BluetoothService.enabled
          model: BluetoothService.allDevices

          Text {
            font.family: Theme.font
            anchors.centerIn: parent
            text: "No devices"
            color: Colors.text_variant1
            font.pixelSize: 12
            visible: deviceList.count === 0
          }

          delegate: Rectangle {
            id: deviceItem
            required property var modelData
            property bool isProcessing: false
            onIsConnectedChanged: isProcessing = false

            property bool isConnected: modelData.connected

            width: deviceList.width
            height: 55
            color: deviceArea.containsMouse 
            ? Colors.bt_device_item_hovered 
            : Colors.bt_device_item_bg
            radius: 6

            Behavior on color { ColorAnimation { duration: 100 } }

            RowLayout {
              anchors.fill: parent
              anchors.leftMargin: 12
              anchors.rightMargin: 12
              spacing: 8

              Text {
                font.family: Theme.iconFont
                Layout.alignment: Qt.AlignVCenter
                topPadding: -2
                text: {
                  var ic = deviceItem.modelData.icon
                  if (ic.includes("headset") || ic.includes("headphone") || ic.includes("audio")) return "󰋋"
                  if (ic.includes("phone"))    return "󰄜"
                  if (ic.includes("keyboard")) return "󰌌"
                  if (ic.includes("mouse"))    return "󰍽"
                  if (ic.includes("computer")) return "󰇄"
                  return "󰂯"
                }
                color: deviceItem.isConnected ? Colors.bt_device_icon_connected : Colors.bt_device_icon_disconnected
                font.pixelSize: 32
              }

              ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Text {
                  font.family: Theme.font
                  text: deviceItem.modelData.name
                  color: Colors.bt_device_name
                  font.pixelSize: 12
                  elide: Text.ElideRight
                  Layout.fillWidth: true
                }

                // ── Teks Status Gabungan (Pintar) ──
                Text {
                  font.family: Theme.font
                  visible: deviceItem.isProcessing || deviceItem.isConnected || deviceItem.modelData.paired
                  text: {
                    if (deviceItem.isProcessing) return deviceItem.isConnected ? "Disconnecting..." : "Connecting..."
                    if (deviceItem.isConnected) return "Connected"
                    if (deviceItem.modelData.paired) return "Paired"
                    return ""
                  }
                  color: deviceItem.isProcessing
                    ? Colors.bt_device_status_processing
                    : deviceItem.isConnected
                      ? Colors.bt_device_status_connected
                      : Colors.bt_device_status_paired
                  font.pixelSize: 11
                }
              }

              // ── Tombol On/Off ──
              Rectangle {
                width: 40; height: 22
                radius: 11
                color: deviceItem.isProcessing
                  ? Colors.bt_device_toggle_loading_bg
                  : deviceItem.isConnected
                    ? Colors.bt_device_toggle_active_bg
                    : Colors.bt_device_toggle_inactive_bg
                Behavior on color { ColorAnimation { duration: 150 } }
                Text {
                  font.family: Theme.font
                  anchors.centerIn: parent
                  text: deviceItem.isProcessing ? "..." : (deviceItem.isConnected ? "On" : "Off")
                  color: deviceItem.isProcessing
                    ? Colors.bt_device_toggle_loading_text
                    : deviceItem.isConnected
                      ? Colors.bt_device_toggle_active_text
                      : Colors.bt_device_toggle_inactive_text
                  font.pixelSize: 11
                  font.bold: true
                }
              } 
            }

            MouseArea {
              id: deviceArea
              anchors.fill: parent
              hoverEnabled: true
              onClicked: {
                deviceItem.isProcessing = true
                if (deviceItem.isConnected) {
                  deviceItem.modelData.disconnect()
                  root.displayToast("Disconnecting from " + deviceItem.modelData.name + "...", false)
                } else {
                  deviceItem.modelData.connect()
                  root.displayToast("Connecting to " + deviceItem.modelData.name + "...", false)
                }
              }
            }
          }
        }

        Item {
          Layout.fillHeight: true
          visible: !BluetoothService.enabled
        } 
      }

      Rectangle {
        id: toastContainer
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 24
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(toastLabel.implicitWidth + 32, parent.width - 48)
        height: 32
        radius: 16
        
        color: Colors.toast_bg
        border.color: root.isToastError ? Colors.error : Colors.toast_border
        border.width: 1
        
        opacity: root.showToast ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }

        Text {
          font.family: Theme.font
          id: toastLabel
          anchors.centerIn: parent
          width: Math.min(implicitWidth, parent.width - 32)
          elide: Text.ElideRight
          text: root.toastMsg
          color: Colors.toast_text
          font.pixelSize: 11
          font.bold: true
        }

        Timer {
          id: toastTimer
          interval: 3500
          onTriggered: root.showToast = false
        }
      }

    }

  }
}
