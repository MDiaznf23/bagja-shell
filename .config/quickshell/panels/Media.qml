import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import "../services"
import "../components"
import ".."

Item {
  id: root
  implicitWidth: 208
  implicitHeight: mediaColumn.implicitHeight

  property bool showDropdown: false
  readonly property var media: MediaState.mediaData
  readonly property bool playing: media.status === "Playing"

  function formatTime(us) {
    var s = Math.floor((us || 0) / 1000000)
    return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0")
  }

  ColumnLayout {
    id: mediaColumn
    width: parent.width
    spacing: 12

    // Sampul
    ClippingRectangle {
      Layout.preferredWidth: 208
      Layout.preferredHeight: 176
      radius: Theme.radiusCard
      color: Theme.card

      SvgIcon {
        anchors.centerIn: parent
        source: Icons.url("play")
        size: 32
        color: Theme.textFaint
        visible: cover.status !== Image.Ready
      }
      Image {
        id: cover
        anchors.fill: parent
        source: root.media.cover ? "file://" + root.media.cover : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        opacity: status === Image.Ready ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 300 } }
      }
    }

    // Judul dan pemutar
    RowLayout {
      Layout.fillWidth: true
      spacing: 8
      ColumnLayout {
        Layout.fillWidth: true
        spacing: 1
        Text {
          Layout.fillWidth: true
          text: root.media.title || "No song playing"
          color: Theme.text
          font.family: Theme.font
          font.pixelSize: 15
          font.weight: Font.DemiBold
          elide: Text.ElideRight
        }
        Text {
          Layout.fillWidth: true
          text: root.media.artist || "Unknown artist"
          color: Theme.textMuted
          font.family: Theme.font
          font.pixelSize: 12
          elide: Text.ElideRight
        }
      }
      MediaButton {
        icon: "chevron-down"
        width: 30
        visible: MediaState.playerList.length > 1
        rotation: root.showDropdown ? 180 : 0
        onClicked: root.showDropdown = !root.showDropdown
      }
    }

    // Progres bergelombang
    ColumnLayout {
      Layout.fillWidth: true
      spacing: 2

      Item {
        Layout.fillWidth: true
        Layout.preferredHeight: 16

        Rectangle {
          x: wave.currentW
          width: parent.width - x
          height: 3
          radius: 1.5
          anchors.verticalCenter: parent.verticalCenter
          color: Theme.track
        }

        Canvas {
          id: wave
          anchors.fill: parent
          property real currentW: Math.max(4, width * progress)
          property real phase: 0
          property color tint: Theme.accent
          property real progress: root.media.length > 0 ? Math.min(root.media.position / root.media.length, 1) : 0
          Behavior on progress { NumberAnimation { duration: 1000 } }
          NumberAnimation on phase {
            from: 0; to: Math.PI * 2; duration: 3000
            loops: Animation.Infinite
            running: root.playing && root.visible
          }
          onPhaseChanged: requestPaint()
          onProgressChanged: requestPaint()
          onTintChanged: requestPaint()
          Connections { target: root; function onPlayingChanged() { wave.requestPaint() } }
          onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var h = height / 2, amp = root.playing ? 3 : 0
            ctx.beginPath()
            ctx.lineWidth = 3
            ctx.lineCap = "round"
            ctx.strokeStyle = tint
            ctx.moveTo(2, h)
            for (var x = 2; x <= currentW - 2; x++) {
              var fade = Math.min(1, x / 15) * Math.min(1, (currentW - x) / 10)
              ctx.lineTo(x, h + Math.sin(x * 0.2 - phase) * amp * fade)
            }
            ctx.stroke()
          }
        }

        Rectangle {
          width: 4
          height: 14
          radius: 2
          x: wave.currentW - 2
          anchors.verticalCenter: parent.verticalCenter
          color: Theme.accent
        }
      }

      RowLayout {
        Layout.fillWidth: true
        Text { text: root.formatTime(root.media.position); color: Theme.textMuted; font.family: Theme.font; font.pixelSize: 11; Layout.fillWidth: true }
        Text { text: root.formatTime(root.media.length); color: Theme.textMuted; font.family: Theme.font; font.pixelSize: 11 }
      }
    }

    // Tombol
    Row {
      Layout.alignment: Qt.AlignHCenter
      spacing: 14
      MediaButton { icon: "skip-back"; anchors.verticalCenter: parent.verticalCenter; onClicked: MediaState.executePlayerctl("previous") }
      MediaButton { icon: root.playing ? "pause" : "play"; primary: true; onClicked: MediaState.executePlayerctl("play-pause") }
      MediaButton { icon: "skip-forward"; anchors.verticalCenter: parent.verticalCenter; onClicked: MediaState.executePlayerctl("next") }
    }

    // Visualisasi suara
    Item {
      Layout.fillWidth: true
      Layout.preferredHeight: 26

      Process {
        running: root.visible
        command: ["bash", Quickshell.shellDir + "/scripts/cava.sh"]
        stdout: SplitParser {
          onRead: data => {
            var v = data.trim().split(";").filter(x => x !== "").map(x => parseInt(x)).filter(x => !isNaN(x))
            if (v.length > 0) bars.levels = v
          }
        }
      }

      Row {
        id: bars
        property var levels: []
        anchors.fill: parent
        spacing: 2
        Repeater {
          model: bars.levels.length
          Rectangle {
            required property int index
            width: Math.max(1, (bars.width - 2 * (bars.levels.length - 1)) / bars.levels.length)
            height: Math.max(2, Math.min(100, bars.levels[index] || 0) / 100 * bars.height)
            radius: 1
            y: bars.height - height
            color: Qt.alpha(Theme.accent, 0.75)
          }
        }
      }
    }
  }

  // Pilih pemutar
  Rectangle {
    visible: root.showDropdown && MediaState.playerList.length > 0
    width: 208
    height: MediaState.playerList.length * 32 + 8
    y: 232
    z: 10
    color: Theme.base
    radius: Theme.radiusItem
    border.color: Theme.line
    border.width: 1

    Column {
      anchors.fill: parent
      anchors.margins: 4
      Repeater {
        model: MediaState.playerList
        Rectangle {
          required property var modelData
          width: 200
          height: 32
          radius: 8
          color: playerArea.containsMouse ? Theme.cardHover : "transparent"
          Text {
            anchors.verticalCenter: parent.verticalCenter
            x: 10
            width: 160
            elide: Text.ElideRight
            text: modelData.player
            color: MediaState.selectedPlayer === modelData.player ? Theme.accent : Theme.text
            font.family: Theme.font
            font.pixelSize: 12
          }
          Rectangle {
            width: 7; height: 7; radius: 3.5
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            color: modelData.status === "Playing" ? Theme.accent : Theme.track
          }
          MouseArea {
            id: playerArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
              MediaState.selectedPlayer = modelData.player
              root.showDropdown = false
            }
          }
        }
      }
    }
  }
}
