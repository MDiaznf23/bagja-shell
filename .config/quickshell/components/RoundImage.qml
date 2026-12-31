import QtQuick
import QtQuick.Effects

// Gambar dengan sudut membulat
Item {
  id: root

  property url source
  property real radius: 12
  readonly property bool ready: image.status === Image.Ready

  Image {
    id: image
    anchors.fill: parent
    source: root.source
    sourceSize: Qt.size(root.width * 2, root.height * 2)
    fillMode: Image.PreserveAspectCrop
    asynchronous: true
    smooth: true
    mipmap: true
    visible: false
  }

  Item {
    id: shape
    anchors.fill: parent
    layer.enabled: true
    layer.smooth: true
    visible: false
    Rectangle { anchors.fill: parent; radius: root.radius }
  }

  MultiEffect {
    anchors.fill: parent
    source: image
    visible: root.ready
    maskEnabled: true
    maskSource: shape
    maskThresholdMin: 0.5
    maskSpreadAtMin: 1
  }
}
