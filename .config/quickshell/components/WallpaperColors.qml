import QtQuick
import Quickshell

QtObject {
  id: root
  property string path: ""
  property var found: []

  property ColorQuantizer quantizer: ColorQuantizer {
    source: root.path !== "" ? "file://" + root.path.split("/").map(encodeURIComponent).join("/") : ""
    depth: 4          // 16 warna dominan
    rescaleSize: 64
    onColorsChanged: {
      var list = []
      for (var i = 0; i < colors.length; i++) list.push(colors[i])
      root.found = list
    }
  }
}
