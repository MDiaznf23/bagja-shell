import QtQuick
import "../services"
import "../components"
import ".."

TipFrame {
  id: tip

  function duration(m) {
    var h = Math.floor(m / 60)
    return (h > 0 ? h + "h " : "") + (m % 60) + "m"
  }

  icon: StateGlobals.batIconSource
  lit: StateGlobals.batCharging
  title: "Battery"
  figure: StateGlobals.batDesc
  subtitle: StateGlobals.batFull || (StateGlobals.batCharging && StateGlobals.batCapacity >= 100) ? "Fully charged"
    : StateGlobals.batCharging ? "Charging" : "On battery"

  TipBar {
    value: StateGlobals.batCapacity
    tint: StateGlobals.batCharging || StateGlobals.batCapacity > 20 ? Theme.accent : Colors.gauge_critical
  }
  TipRow {
    visible: StateGlobals.batMinutes > 0
    name: StateGlobals.batCharging ? "Full in" : "Time left"
    value: tip.duration(StateGlobals.batMinutes)
  }
  TipRow { visible: StateGlobals.batWatt > 0; name: "Power"; value: StateGlobals.batWatt.toFixed(1) + " W" }
  TipRow { visible: StateGlobals.batHealth > 0; name: "Health"; value: StateGlobals.batHealth + "%" }
  TipRow { name: "Model"; value: StateGlobals.batModel }
}
