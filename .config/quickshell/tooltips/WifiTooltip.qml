import QtQuick
import Quickshell
import Quickshell.Io
import "../services"
import "../components"
import ".."

TipFrame {
  id: tip
  readonly property bool on: StateGlobals.wifiConnected
  readonly property var speeds: StateGlobals.wifiDesc.match(/↓(.*?)\s*↑(.*)/)
  property string address: ""

  icon: on ? Icons.url("wifi") : Icons.url("wifi-off")
  lit: on
  title: on ? StateGlobals.wifiSSID : "Wifi"
  subtitle: on ? "Connected" : StateGlobals.wifiPowered ? "Not connected" : "Off"
  figure: on ? StateGlobals.wifiSignal + "%" : ""

  onOpenChanged: if (open) findAddress.running = true

  Process {
    id: findAddress
    command: ["bash", "-c", "hostname -I | awk '{print $1}'"]
    stdout: SplitParser { onRead: data => tip.address = data.trim() }
  }

  TipBar {
    visible: tip.on
    value: StateGlobals.wifiSignal
    tint: StateGlobals.wifiSignal > 30 ? Theme.accent : Colors.gauge_warning
  }
  TipRow { visible: tip.on && !!tip.speeds; name: "Download"; value: tip.speeds ? tip.speeds[1] : "" }
  TipRow { visible: tip.on && !!tip.speeds; name: "Upload"; value: tip.speeds ? tip.speeds[2] : "" }
  TipRow { visible: tip.on; name: "Security"; value: StateGlobals.wifiSecurity || "Open" }
  TipRow { visible: tip.on && tip.address !== ""; name: "IP address"; value: tip.address }
  TipRow { visible: !tip.on; name: "Network"; value: "None" }
}
