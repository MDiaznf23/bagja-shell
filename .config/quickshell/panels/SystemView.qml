import QtQuick
import QtQuick.Layouts
import Quickshell
import "../services"
import "../components"
import ".."

// Tab System: riwayat CPU dan RAM satu menit terakhir, lalu disk, jaringan, baterai
Item {
  id: root
  property var stats: ({})
  property var cpuHistory: []
  property var ramHistory: []

  readonly property int cpu: parseInt(stats.cpu_usage) || 0
  readonly property int ram: parseInt(stats.mem_perc) || 0
  readonly property int disk: parseInt(stats.disk_perc) || 0
  readonly property var speeds: StateGlobals.wifiDesc.match(/↓(.*?)\s*↑(.*)/)

  function level(v) { return v >= 90 ? Colors.gauge_critical : v >= 75 ? Colors.gauge_warning : Theme.accent }
  function push(list, v) { return list.concat([v]).slice(-30) }

  onStatsChanged: {
    if (stats.mem_total === undefined || stats.mem_total === "0") return
    cpuHistory = push(cpuHistory, cpu)
    ramHistory = push(ramHistory, ram)
  }

  GridLayout {
    anchors.fill: parent
    columns: 2
    uniformCellWidths: true
    rowSpacing: 12
    columnSpacing: 12

    StatCard {
      Layout.fillWidth: true
      Layout.fillHeight: true
      title: "CPU"
      value: root.cpu + "%"
      note: (root.stats.cpu_temp || "0") + "°C"
      HistoryGraph { anchors.fill: parent; anchors.topMargin: 10; values: root.cpuHistory; tint: root.level(root.cpu) }
    }

    StatCard {
      Layout.fillWidth: true
      Layout.fillHeight: true
      title: "Memory"
      value: root.ram + "%"
      note: (root.stats.mem_used || "0") + " / " + (root.stats.mem_total || "0")
      HistoryGraph { anchors.fill: parent; anchors.topMargin: 10; values: root.ramHistory; tint: root.level(root.ram) }
    }

    StatCard {
      Layout.fillWidth: true
      Layout.preferredHeight: 124
      Layout.maximumHeight: 124
      title: "Disk"
      value: root.disk + "%"
      tint: root.disk >= 90 ? Colors.gauge_critical : Theme.text
      note: (root.stats.disk_used || "0") + " / " + (root.stats.disk_total || "0")
      Rectangle {
        x: 18; y: 10
        width: parent.width - 36
        height: 8
        radius: 4
        color: Theme.track
        Rectangle {
          width: parent.width * Math.min(100, root.disk) / 100
          height: 8
          radius: 4
          color: root.level(root.disk)
        }
      }
    }

    RowLayout {
      Layout.fillWidth: true
      Layout.fillHeight: false
      Layout.preferredHeight: 124
      Layout.maximumHeight: 124
      spacing: 12
      uniformCellSizes: true

      StatCard {
        Layout.fillWidth: true
        Layout.fillHeight: true
        title: "Network"
        Column {
          x: 18
          y: 40 - parent.y
          spacing: 8
          Text { text: root.speeds ? "↓ " + root.speeds[1] : StateGlobals.wifiDesc; color: Theme.text; font.family: Theme.font; font.pixelSize: 16; font.weight: Font.DemiBold }
          Text { visible: !!root.speeds; text: root.speeds ? "↑ " + root.speeds[2] : ""; color: Theme.text; font.family: Theme.font; font.pixelSize: 16; font.weight: Font.DemiBold }
        }
      }
      StatCard {
        Layout.fillWidth: true
        Layout.fillHeight: true
        title: "Battery"
        value: StateGlobals.batDesc
        SvgIcon {
          anchors { right: parent.right; rightMargin: 16 }
          y: 14 - parent.y
          source: StateGlobals.batIconSource
          size: 18
          color: Theme.accent
        }
        Text {
          x: 18; y: 4
          text: StateGlobals.batCharging ? "Charging" : "On battery"
          color: Theme.textMuted
          font.family: Theme.font
          font.pixelSize: 13
        }
      }
    }
  }
}
