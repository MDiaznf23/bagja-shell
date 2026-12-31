import QtQuick
import ".."

Item {
  property int size: 100
  property string label: ""
  property int value: 0          
  property string valueText: ""  
  property string subText: ""    
  property string arcColor: Colors.arcColor

  width: size
  height: size

  Rectangle {
    anchors.fill: parent
    radius: width / 2
    color: Theme.card
  }

  Canvas {
    id: arcCanvas
    anchors.fill: parent

    property real progress: value / 100.0

    onProgressChanged: requestPaint()

    onPaint: {
      var ctx = getContext("2d")
      ctx.reset()

      var cx = width / 2
      var cy = height / 2
      var r = width / 2 - 5
      var lineW = 4

      // Track (background arc)
      ctx.beginPath()
      ctx.arc(cx, cy, r, 0, Math.PI * 2)
      ctx.strokeStyle = Colors.background_arc
      ctx.lineWidth = lineW
      ctx.stroke()

      // Progress arc 
      var startAngle = -Math.PI / 2
      var endAngle = startAngle + (Math.PI * 2 * progress)

      ctx.beginPath()
      ctx.arc(cx, cy, r, startAngle, endAngle)
      ctx.strokeStyle = arcColor
      ctx.lineWidth = lineW
      ctx.lineCap = "round"
      ctx.stroke()
    }
  }

  Column {
    anchors.centerIn: parent
    spacing: 2

    Text {
      font.family: Theme.font
      anchors.horizontalCenter: parent.horizontalCenter
      text: label
      color: Colors.text
      font.pixelSize: size > 110 ? 13 : 11
      font.bold: true
    }
    Text {
      font.family: Theme.font
      anchors.horizontalCenter: parent.horizontalCenter
      text: valueText
      color: arcColor
      font.pixelSize: size > 110 ? 22 : 18
      font.bold: true
    }
    Text {
      font.family: Theme.font
      anchors.horizontalCenter: parent.horizontalCenter
      text: subText
      color: Colors.text_variant1
      font.pixelSize: 11
      visible: subText !== ""
    }
  }
}
