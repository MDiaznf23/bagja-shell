import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../services"
import "../components"
import ".."

// Pomodoro: bonsai tumbuh selama fokus dan berbunga saat sesi selesai
Rectangle {
  id: root
  color: Theme.card
  radius: Theme.radiusCard

  property int customMinutes: 15
  property int totalSeconds: customMinutes * 60
  property int remaining: totalSeconds
  property bool running: false
  property bool finished: false
  readonly property bool untouched: !running && !finished && remaining === totalSeconds

  function reset() {
    running = false
    finished = false
    totalSeconds = customMinutes * 60
    remaining = totalSeconds
  }

  function addMinutes(n) {
    customMinutes = Math.max(1, Math.min(60, customMinutes + n))
    reset()
  }

  function toggle() {
    if (finished) { reset(); return }
    if (!running) startNotify.running = true
    running = !running
  }

  Process { id: finishedNotify; command: ["notify-send", "-a", "Pomodoro", "Focus session done", "Nice work. Time for a break."] }
  Process { id: startNotify; command: ["notify-send", "-a", "Pomodoro", "Focus session started", "Good luck!"] }

  Timer {
    interval: 1000
    repeat: true
    running: root.running
    onTriggered: {
      if (root.remaining > 0) root.remaining--
      if (root.remaining === 0) {
        root.running = false
        root.finished = true
        finishedNotify.running = true
      }
    }
  }

  ColumnLayout {
    anchors.fill: parent
    anchors.topMargin: 10
    anchors.leftMargin: 14
    anchors.rightMargin: 14
    anchors.bottomMargin: 12
    spacing: 6

    Bonsai {
      Layout.fillWidth: true
      Layout.fillHeight: true
      growth: root.finished ? 1 : 1 - root.remaining / Math.max(1, root.totalSeconds)
    }

    RowLayout {
      Layout.fillWidth: true
      spacing: 8

      ColumnLayout {
        spacing: 0
        Text {
          text: String(Math.floor(root.remaining / 60)).padStart(2, "0") + ":" + String(root.remaining % 60).padStart(2, "0")
          color: root.finished ? Theme.accent : Theme.text
          font.family: Theme.font
          font.pixelSize: 26
          font.weight: Font.DemiBold
        }
        Text {
          text: root.finished ? "Session done" : root.running ? "Focusing" : root.untouched ? "Ready" : "Paused"
          color: Theme.textMuted
          font.family: Theme.font
          font.pixelSize: 12
        }
      }

      Item { Layout.fillWidth: true }

      PomodoroButton { icon: "minus"; visible: root.untouched; onClicked: root.addMinutes(-1) }
      PomodoroButton { icon: "plus"; visible: root.untouched; onClicked: root.addMinutes(1) }
      PomodoroButton { icon: "rotate-ccw"; visible: !root.untouched; onClicked: root.reset() }
      PomodoroButton { icon: root.finished ? "rotate-cw" : root.running ? "pause" : "play"; primary: true; onClicked: root.toggle() }
    }
  }
}
