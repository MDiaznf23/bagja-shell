import QtQuick
import "../services"
import "../components"
import ".."

TipFrame {
  id: tip
  readonly property var days: StateGlobals.weatherForecast
  readonly property var today: days.length > 0 ? days[0] : null

  implicitWidth: 340
  icon: StateGlobals.weatherIconSource
  title: StateGlobals.weatherText
  subtitle: StateGlobals.weatherCity
  figure: StateGlobals.weatherTemp.replace("C", "")

  TipRow { visible: !!tip.today && !!tip.today.min; name: "High / low"; value: tip.today && tip.today.min ? tip.today.max.replace("C", "") + " / " + tip.today.min.replace("C", "") : "" }
  TipRow { visible: !!tip.today && !!tip.today.rain; name: "Rain"; value: tip.today && tip.today.rain ? tip.today.rain.replace("mm", " mm") : "" }
  TipRow { visible: !!tip.today && !!tip.today.wind; name: "Wind"; value: tip.today && tip.today.wind ? tip.today.wind + " kn" : "" }

  // Prakiraan 5 hari, langsung di panel dan hanya dipisah garis tipis
  Item {
    visible: tip.days.length > 0
    width: parent.width
    height: 98

    Rectangle {
      y: 8
      width: parent.width
      height: 1
      color: Theme.line
    }

    Row {
      y: 24
      width: parent.width
      Repeater {
        model: tip.days
        Column {
          required property var modelData
          required property int index
          width: parent.width / Math.max(1, tip.days.length)
          spacing: 7
          Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: index === 0 ? "Today" : modelData.day
            color: index === 0 ? Theme.accent : Theme.textMuted
            font.family: Theme.font
            font.pixelSize: 11
            font.weight: Font.Medium
          }
          SvgIcon {
            anchors.horizontalCenter: parent.horizontalCenter
            source: modelData.iconSource
            size: 22
            color: index === 0 ? Theme.accent : Theme.text
          }
          Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: String(modelData.max).replace("C", "")
            color: Theme.text
            font.family: Theme.font
            font.pixelSize: 13
            font.weight: Font.DemiBold
          }
        }
      }
    }
  }
}
