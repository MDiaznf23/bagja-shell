import QtQuick
import QtQuick.Layouts
import Quickshell
import "../services"
import "../components"
import ".."

// Isi tab utama Dashboard: jam, cuaca, sistem, pomodoro, kalender
Item {
  id: root
  property var stats: ({})
  implicitWidth: 632
  implicitHeight: 348

  // Jam
  Row {
    x: 8
    height: 104
    spacing: 22
    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: Qt.formatTime(StateGlobals.clockDateMin, "HH:mm")
      color: Theme.text
      font.family: Theme.font
      font.pixelSize: 80
      font.weight: Font.Medium
      font.letterSpacing: -3
    }
    Column {
      anchors.verticalCenter: parent.verticalCenter
      spacing: 1
      Text { text: Qt.formatDate(StateGlobals.clockDateMin, "dddd"); color: Theme.text; font.family: Theme.font; font.pixelSize: 16; font.weight: Font.Medium }
      Text { text: Qt.formatDate(StateGlobals.clockDateMin, "d MMMM"); color: Theme.textMuted; font.family: Theme.font; font.pixelSize: 16 }
    }
  }

  // Cuaca
  Row {
    anchors.right: parent.right
    anchors.rightMargin: 8
    height: 104
    spacing: 14
    SvgIcon {
      anchors.verticalCenter: parent.verticalCenter
      source: StateGlobals.weatherIconSource
      color: Theme.accent
      size: 44
    }
    Column {
      anchors.verticalCenter: parent.verticalCenter
      Text { text: StateGlobals.weatherTemp || "–"; color: Theme.text; font.family: Theme.font; font.pixelSize: 28; font.weight: Font.Medium }
      Text {
        width: Math.min(implicitWidth, 130)
        elide: Text.ElideRight
        text: StateGlobals.weatherText
        color: Theme.textMuted
        font.family: Theme.font
        font.pixelSize: 13
      }
      Text {
        visible: text !== ""
        width: Math.min(implicitWidth, 130)
        elide: Text.ElideRight
        text: StateGlobals.weatherCity
        color: Theme.textMuted
        font.family: Theme.font
        font.pixelSize: 13
      }
    }
  }

  RowLayout {
    y: 114
    width: parent.width
    height: 234
    spacing: 12

    // Sistem
    Rectangle {
      Layout.preferredWidth: 136
      Layout.fillHeight: true
      radius: Theme.radiusCard
      color: Theme.card

      ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        Repeater {
          model: [
            { name: "CPU",  value: parseInt(root.stats.cpu_usage) || 0, note: (root.stats.cpu_temp || "0") + "°C" },
            { name: "RAM",  value: parseInt(root.stats.mem_perc) || 0,  note: root.stats.mem_used || "" },
            { name: "Disk", value: parseInt(root.stats.disk_perc) || 0, note: root.stats.disk_used || "" }
          ]
          ColumnLayout {
            required property var modelData
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 5
            RowLayout {
              Layout.fillWidth: true
              Text { text: modelData.name; color: Theme.textMuted; font.family: Theme.font; font.pixelSize: 13; Layout.fillWidth: true }
              Text { text: modelData.value + "%"; color: Theme.text; font.family: Theme.font; font.pixelSize: 16; font.weight: Font.DemiBold }
            }
            Rectangle {
              Layout.fillWidth: true
              Layout.preferredHeight: 6
              radius: 3
              color: Theme.track
              Rectangle {
                width: parent.width * Math.min(100, modelData.value) / 100
                height: 6
                radius: 3
                color: modelData.value > 80 ? Colors.gauge_critical : Theme.accent
                Behavior on width { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }
              }
            }
            Text { text: modelData.note; color: Theme.textMuted; font.family: Theme.font; font.pixelSize: 11 }
          }
        }
      }
    }

    Pomodoro {
      Layout.preferredWidth: 254
      Layout.fillHeight: true
    }

    // Kalender
    Rectangle {
      id: cal
      Layout.fillWidth: true
      Layout.fillHeight: true
      radius: Theme.radiusCard
      color: Theme.card

      readonly property var now: StateGlobals.clockDateMin
      readonly property int first: (new Date(now.getFullYear(), now.getMonth(), 1).getDay() + 6) % 7
      readonly property int count: new Date(now.getFullYear(), now.getMonth() + 1, 0).getDate()
      readonly property int before: new Date(now.getFullYear(), now.getMonth(), 0).getDate()
      readonly property int cells: Math.ceil((first + count) / 7) * 7

      Text {
        id: calTitle
        x: 18; y: 14
        text: Qt.formatDate(cal.now, "MMMM yyyy")
        color: Theme.text
        font.family: Theme.font
        font.pixelSize: 13
        font.weight: Font.DemiBold
      }

      Grid {
        id: calGrid
        x: 12
        y: 38
        columns: 7
        readonly property real cw: (cal.width - 24) / 7
        readonly property real ch: (cal.height - 48) / (cal.cells / 7 + 1)

        Repeater {
          model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
          Text {
            required property string modelData
            width: calGrid.cw; height: calGrid.ch
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: modelData
            color: Theme.textMuted
            font.family: Theme.font
            font.pixelSize: 11
          }
        }
        Repeater {
          model: cal.cells
          Item {
            required property int index
            readonly property int day: index - cal.first + 1
            readonly property bool outside: day < 1 || day > cal.count
            readonly property bool today: day === cal.now.getDate()
            width: calGrid.cw; height: calGrid.ch
            Rectangle {
              anchors.centerIn: parent
              width: 24; height: 24; radius: 12
              color: Theme.accent
              visible: today
            }
            Text {
              anchors.centerIn: parent
              text: day < 1 ? cal.before + day : day > cal.count ? day - cal.count : day
              color: today ? Theme.accentText : outside ? Theme.textFaint : Theme.text
              font.family: Theme.font
              font.pixelSize: 12
              font.weight: today ? Font.DemiBold : Font.Normal
            }
          }
        }
      }
    }
  }
}
