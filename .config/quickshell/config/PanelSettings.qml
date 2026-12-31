import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Quickshell.Services.Pipewire
import ".."
import "../components"
import "../services"

PanelWindow {
  id: root

  implicitWidth: 340
  implicitHeight: body.implicitHeight + Theme.padTop + Theme.pad

  property bool nightModeOn: false

  property bool wifiEnabled: false
  property bool dndActive: false 
  signal dndToggled()
  
  Process {
    id: wifiStatusCheck
    command: ["bash", "-c", "nmcli radio wifi"]
    running: true
    stdout: StdioCollector {
      onStreamFinished: {
        root.wifiEnabled = text.trim() === "enabled"
      }
    }
  }

  Process {
    id: audioEventWatcher
    command: ["bash", "-c", "pactl subscribe | grep --line-buffered \"Event 'change' on sink\""]
    running: true
    stdout: SplitParser {
      onRead: data => {
        panelGetVolume.running = true
      }
    }
  }

  Timer {
    interval: 3000
    repeat: true
    running: true
    onTriggered: wifiStatusCheck.running = true
  }

  PwObjectTracker { objects: [Pipewire.defaultAudioSink] }

  signal openBluetooth()
  signal openWifi()
  signal openAudio()
  signal requestClose()

  anchors {
    top: true
    bottom: true
    left: true
    right: true
  }

  margins {
    top: Theme.barHeight - 1
  }

  color: "transparent"

  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  property bool isShowing: false

  Timer {
    id: showTimer
    interval: 16
    onTriggered: root.isShowing = true
  }

  onVisibleChanged: {
    if (visible) {
      isShowing = false
      showTimer.start()
      panelGetVolume.running = true
      panelGetBrightness.running = true
    } else {
      isShowing = false  
    }
  }

  // Klik di area mana pun di luar panel -> minta tutup
  MouseArea {
    anchors.fill: parent
    onClicked: root.requestClose()
  }

  AttachedPanel {
    id: mainRect
    side: "topRight"
    open: root.isShowing
    originX: x
    originY: Theme.barHeight - 1
    screenW: root.width
    screenH: root.height + Theme.barHeight - 1
    width: root.implicitWidth
    height: root.implicitHeight
    anchors.top: parent.top
    anchors.right: parent.right
    anchors.rightMargin: Theme.sideWidth - 1

    Process {
      id: panelGetVolume
      command: ["bash", "-c", "wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{printf \"%.0f\", $2 * 100}'"]
      running: true
      stdout: StdioCollector {
        onStreamFinished: {
          var vol = parseInt(text.trim())
          if (!isNaN(vol) && !volumeSlider.pressed) volumeSlider.value = vol
        }
      }
    }

    // Skala -e4 sama dengan tombol kecerahan di keyboard, jadi angkanya sesuai yang terlihat
    Process {
      id: panelGetBrightness
      command: ["bash", "-c", "brightnessctl -c backlight get | awk -v m=$(brightnessctl -c backlight max) 'm > 0 {printf \"%.0f\", 100 * ($1 / m) ^ 0.25}'"]
      running: true
      stdout: StdioCollector {
        onStreamFinished: {
          var bright = parseInt(text.trim())
          if (!isNaN(bright) && !brightnessSlider.pressed) brightnessSlider.value = bright
        }
      }
    }

    Timer {
      id: volumeApplyTimer
      interval: 40
      onTriggered: Quickshell.execDetached(["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", (volumeSlider.value / 100).toFixed(2)])
    }

    Timer {
      id: brightnessApplyTimer
      interval: 40
      onTriggered: Quickshell.execDetached(["brightnessctl", "-c", "backlight", "-e4", "-n2", "s", Math.round(brightnessSlider.value) + "%"])
    }

    ColumnLayout {
      id: body
      x: Theme.pad
      y: Theme.padTop
      width: parent.width - Theme.pad - Theme.padBar
      spacing: 10

      GridLayout {
        Layout.fillWidth: true
        columns: 2
        uniformCellWidths: true
        rowSpacing: 10
        columnSpacing: 10

        QuickToggle {
          Layout.fillWidth: true
          icon: root.wifiEnabled ? "wifi" : "wifi-off"
          label: "Wifi"
          active: root.wifiEnabled
          status: !root.wifiEnabled ? "Off" : StateGlobals.wifiConnected ? (StateGlobals.wifiSSID || "Connected") : "Not connected"
          onClicked: root.openWifi()
        }
        QuickToggle {
          Layout.fillWidth: true
          icon: BluetoothService.enabled ? "bluetooth" : "bluetooth-off"
          label: "Bluetooth"
          active: BluetoothService.enabled
          status: !BluetoothService.enabled ? "Off" : BluetoothService.hasConnected ? BluetoothService.connectedDevices[0].name : "On"
          onClicked: root.openBluetooth()
        }
        QuickToggle {
          Layout.fillWidth: true
          icon: "speaker"
          label: "Audio"
          status: Pipewire.defaultAudioSink ? (Pipewire.defaultAudioSink.description || Pipewire.defaultAudioSink.name || "Output") : "No output"
          onClicked: root.openAudio()
        }
        QuickToggle {
          Layout.fillWidth: true
          icon: "moon"
          label: "Night mode"
          active: root.nightModeOn
          status: active ? "On" : "Off"
          onClicked: {
            root.nightModeOn = !root.nightModeOn
            Quickshell.execDetached(["/bin/bash", Quickshell.shellDir + "/scripts/toggle_night_mode.sh"])
          }
        }
        QuickToggle {
          Layout.fillWidth: true
          icon: root.dndActive ? "bell-off" : "bell"
          label: "Silent"
          active: root.dndActive
          status: active ? "On" : "Off"
          onClicked: root.dndToggled()
        }
        QuickToggle {
          Layout.fillWidth: true
          icon: "pipette"
          label: "Color picker"
          status: "Copy a color"
          onClicked: Quickshell.execDetached(["hyprpicker", "-a"])
        }
      }

      QuickSlider {
        id: brightnessSlider
        Layout.fillWidth: true
        from: 1
        icon: Icons.brightness(value)
        onMoved: if (!brightnessApplyTimer.running) brightnessApplyTimer.start()
      }
      QuickSlider {
        id: volumeSlider
        Layout.fillWidth: true
        icon: Icons.volume(value, StateGlobals.volMuted)
        onMoved: if (!volumeApplyTimer.running) volumeApplyTimer.start()
      }
    }
  }
}
