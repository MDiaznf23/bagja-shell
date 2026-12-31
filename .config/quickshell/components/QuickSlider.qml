import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Effects
import ".."

// Slider tebal: ikon dan angka berada di dalam batangnya
Slider {
  id: root
  property url icon

  implicitHeight: 42
  padding: 0
  from: 0; to: 100; stepSize: 1

  background: Item {
    Rectangle {
      id: track
      anchors.fill: parent
      radius: Theme.radiusCard
      color: Theme.card
    }

    // Isi dipotong mengikuti sudut batang, jadi rapi juga di nilai kecil
    Item {
      anchors.fill: parent
      layer.enabled: true
      layer.effect: MultiEffect {
        maskEnabled: true
        maskSource: shape
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1.0
      }
      Rectangle {
        width: Math.max(4, root.visualPosition * parent.width)
        height: parent.height
        color: Qt.alpha(Theme.accent, 0.32)
        Rectangle {
          anchors.right: parent.right
          width: 4
          height: parent.height
          color: Theme.accent
        }
      }
    }
    Item {
      id: shape
      anchors.fill: parent
      visible: false
      layer.enabled: true
      Rectangle { anchors.fill: parent; radius: Theme.radiusCard }
    }

    SvgIcon {
      x: 21
      anchors.verticalCenter: parent.verticalCenter
      source: root.icon
      size: 18
      color: Theme.text
    }
    Text {
      anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
      text: Math.round(root.value) + "%"
      color: Theme.text
      font.family: Theme.font
      font.pixelSize: 12
      font.weight: Font.DemiBold
    }
  }
  handle: Item {}
}
