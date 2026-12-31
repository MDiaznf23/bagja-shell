import QtQuick
import QtQuick.Shapes
import ".."

// Panel yang tumbuh dari bar sebagai satu bentuk, lengkap dengan lengkung
// sambungannya. Ukuran item = badan panel; lengkungnya digambar di luar item,
// jadi window perlu ruang ekstra sebesar `ear`.
//
//   side: "top" | "bottom" | "left" | "right"
//         "topLeft" | "topRight" | "bottomLeft" | "bottomRight"
Item {
  id: root

  default property alias content: holder.data
  property string side: "top"
  property bool open: false
  property real originX: 0
  property real originY: 0
  property real screenW: 1920
  property real screenH: 1080
  property real ear: Theme.ear
  property real radius: Theme.radiusPanel
  property int duration: Theme.durPanel

  readonly property bool horizontal: side === "left" || side === "right"
  readonly property bool corner: side.length > 6
  readonly property bool flipY: side.indexOf("bottom") === 0
  readonly property bool flipX: side === "right" || side === "topLeft" || side === "bottomLeft"

  property real progress: open ? 1 : 0
  Behavior on progress {
    NumberAnimation { duration: root.duration; easing.type: Easing.OutQuart }
  }

  // u = sepanjang bar, v = menjauh dari bar
  readonly property real spanU: horizontal ? height : width
  readonly property real depth: (horizontal ? width : height) * progress

  function place(u, v) {
    var x, y
    if (horizontal) { x = side === "left" ? v : width - v; y = u }
    else { x = corner && flipX ? width - u : u; y = flipY ? height - v : v }
    return x.toFixed(2) + " " + y.toFixed(2)
  }

  // Titik-titik siku, lalu setiap siku dibulatkan
  function outline(closed) {
    if (depth < 0.5) return "M 0 0"
    var w = spanU, d = depth, e = Math.min(ear, d / 2), r = Math.min(radius, d / 2)
    var o = 2  // masuk sedikit ke bar supaya tidak ada celah
    var p = [
      { u: -e,  v: 0, r: 0 },
      { u: 0,   v: 0, r: e },
      { u: 0,   v: d, r: r }
    ]
    if (corner) p.push({ u: w, v: d, r: e }, { u: w, v: d + e, r: 0 })
    else p.push({ u: w, v: d, r: r }, { u: w, v: 0, r: e }, { u: w + e, v: 0, r: 0 })

    var k = 0.42, s = "M " + place(p[0].u, p[0].v)
    for (var i = 1; i < p.length - 1; i++) {
      var a = p[i - 1], b = p[i], c = p[i + 1]
      var la = Math.hypot(a.u - b.u, a.v - b.v), lc = Math.hypot(c.u - b.u, c.v - b.v)
      var q = b.r
      var au = (a.u - b.u) / la, av = (a.v - b.v) / la
      var cu = (c.u - b.u) / lc, cv = (c.v - b.v) / lc
      s += " L " + place(b.u + au * q, b.v + av * q)
         + " C " + place(b.u + au * q * k, b.v + av * q * k)
         + " " + place(b.u + cu * q * k, b.v + cv * q * k)
         + " " + place(b.u + cu * q, b.v + cv * q)
    }
    var last = p[p.length - 1]
    s += " L " + place(last.u, last.v)
    if (closed) {
      if (corner) s += " L " + place(w + o, d + e) + " L " + place(w + o, -o) + " L " + place(-e, -o) + " Z"
      else s += " L " + place(w + e, -o) + " L " + place(-e, -o) + " Z"
    }
    return s
  }

  Shape {
    anchors.fill: parent
    visible: root.depth >= 0.5
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
      strokeWidth: -1
      fillGradient: BezelGradient {
        originX: root.originX; originY: root.originY
        screenW: root.screenW; screenH: root.screenH
      }
      PathSvg { path: root.outline(true) }
    }
    ShapePath {
      strokeWidth: 1
      strokeColor: Theme.line
      fillColor: "transparent"
      PathSvg { path: root.outline(false) }
    }
  }

  // Klik di badan panel tidak boleh diteruskan ke area "klik di luar"
  MouseArea { anchors.fill: parent; visible: root.open }

  Item {
    id: clipBox
    clip: root.progress < 1
    visible: root.depth >= 0.5
    opacity: Math.max(0, (root.progress - 0.3) / 0.7)
    x: root.side === "right" ? root.width - root.depth : 0
    y: root.flipY ? root.height - root.depth : 0
    width: root.horizontal ? root.depth : root.width
    height: root.horizontal ? root.height : root.depth

    Item {
      id: holder
      width: root.width
      height: root.height
      x: root.side === "left" ? root.depth - root.width : 0
      y: !root.horizontal && !root.flipY ? root.depth - root.height : 0
    }
  }
}
