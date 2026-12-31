import QtQuick
import "../services"
import "../components"
import ".."

TipFrame {
  id: tip
  readonly property var devices: BluetoothService.connectedDevices

  icon: BluetoothService.iconSource
  lit: BluetoothService.hasConnected
  title: "Bluetooth"
  subtitle: !BluetoothService.enabled ? "Off"
    : devices.length === 0 ? "No devices connected"
    : devices.length === 1 ? "1 device connected" : devices.length + " devices connected"

  Repeater {
    model: tip.devices
    Rectangle {
      id: card
      required property var modelData
      readonly property int charge: modelData.batteryAvailable ? Math.round(modelData.battery * 100) : -1
      width: parent.width
      height: 52
      radius: Theme.radiusItem
      color: Theme.card
      Column {
        anchors { left: parent.left; leftMargin: 14; right: level.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
        Text {
          width: parent.width
          elide: Text.ElideRight
          text: card.modelData.name
          color: Theme.text
          font.family: Theme.font
          font.pixelSize: 13
          font.weight: Font.Medium
        }
        Text {
          width: parent.width
          elide: Text.ElideRight
          text: card.modelData.address
          color: Theme.textMuted
          font.family: Theme.font
          font.pixelSize: 11
        }
      }
      Row {
        id: level
        visible: card.charge >= 0
        width: visible ? implicitWidth : 0
        spacing: 6
        anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
        SvgIcon {
          anchors.verticalCenter: parent.verticalCenter
          source: Icons.battery(card.charge, false)
          size: 16
          color: card.charge > 20 ? Theme.text : Colors.gauge_critical
        }
        Text {
          text: card.charge + "%"
          color: Theme.text
          font.family: Theme.font
          font.pixelSize: 12
          font.weight: Font.Medium
        }
      }
    }
  }
  TipRow {
    visible: tip.devices.length === 0
    name: "Adapter"
    value: !BluetoothService.available ? "Not found" : BluetoothService.enabled ? "Ready" : "Turned off"
  }
}
