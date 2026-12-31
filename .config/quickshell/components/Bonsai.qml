import QtQuick
import QtQuick.Shapes
import ".."

// Bonsai pomodoro. growth 0..1: tunas, batang, cabang, rimbun, berbunga.
Item {
  id: root
  property real growth: 0
  // Gambar diperbarui per 0,5% supaya ringan
  readonly property real step: Math.round(Math.max(0, Math.min(1, growth)) * 200) / 200
  readonly property var art: draw(step)
  readonly property real unit: Math.min(width / 240, height / 206)

  // Di varian monochrome bonsainya ikut tanpa warna
  function leaf(c) {
    var q = Qt.color(c)
    return Theme.mono ? Qt.hsla(0, 0, q.hslLightness, 1) : q
  }

  function draw(g) {
    var f = function(v) { return v.toFixed(1) }
    var cl = function(v) { return Math.max(0, Math.min(1, v)) }
    var ez = function(v) { v = cl(v); return v * v * (3 - 2 * v) }
    var spline = function(P, t) {
      var n = P.length - 1, u = cl(t) * n, i = Math.min(n - 1, Math.floor(u)), k = u - i
      var a = P[Math.max(0, i - 1)], b = P[i], c = P[i + 1], d = P[Math.min(n, i + 2)]
      return [0, 1].map(function(q) {
        return 0.5 * (2 * b[q] + (c[q] - a[q]) * k + (2 * a[q] - 5 * b[q] + 4 * c[q] - d[q]) * k * k
                      + (3 * b[q] - a[q] - 3 * c[q] + d[q]) * k * k * k)
      })
    }
    var o = { wood: "", shine: "", back: "", pads: "", mid: "", top: "", bloom: "", heart: "", sprout: "" }

    var limb = function(P, s, w0, w1, trunk) {
      if (s < 0.03) return spline(P, 0)
      var L = [], R = [], A = [], B = [], n = 26, end
      for (var i = 0; i <= n; i++) {
        var t = (i / n) * s, p = spline(P, t), q = spline(P, t + 0.012), b = spline(P, Math.max(0, t - 0.012))
        var l = Math.hypot(q[0] - b[0], q[1] - b[1]) || 1, nx = -(q[1] - b[1]) / l, ny = (q[0] - b[0]) / l
        var wd = (w0 + (w1 - w0) * Math.pow(i / n, 0.8)) / 2 + (trunk ? 5 * Math.exp(-t * 14) * s : 0)
        var at = function(k) { return f(p[0] - nx * wd * k) + " " + f(p[1] - ny * wd * k) }
        L.push(at(-1)); R.unshift(at(1)); A.push(at(-0.72)); B.unshift(at(-0.1))
        end = p
      }
      o.wood += "M" + L.concat(R).join("L") + "Z"
      if (trunk) o.shine += "M" + A.concat(B).join("L") + "Z"
      return end
    }
    var thick = 0.24 + 0.76 * ez(g / 0.62)
    var tip = limb([[114, 170], [130, 145], [134, 122], [112, 104], [106, 86], [122, 64]],
                   0.14 + 0.86 * ez(g / 0.42), 19 * thick, 4.5 * thick, true)

    var cloud = function(x, y, cw, ch) {
      var q = function(a, b) { return f(x + a * cw) + " " + f(y + b * ch) }
      return "M" + q(-1, 0) + "C" + q(-1.16, -0.5) + " " + q(-0.82, -0.8) + " " + q(-0.54, -0.68)
        + "C" + q(-0.42, -1.14) + " " + q(0.2, -1.2) + " " + q(0.36, -0.76)
        + "C" + q(0.68, -0.94) + " " + q(1.16, -0.5) + " " + q(1, 0)
        + "C" + q(0.62, 0.2) + " " + q(-0.62, 0.2) + " " + q(-1, 0) + "Z"
    }
    var pad = function(x, y, cw, ch, b, far) {
      var s = ez((g - b) / 0.26)
      if (s < 0.03) return
      cw *= s; ch *= s
      if (far) { o.back += cloud(x, y, cw, ch); return }
      o.pads += cloud(x, y, cw, ch)
      o.mid += cloud(x - cw * 0.03, y - ch * 0.2, cw * 0.86, ch * 0.8)
      o.top += cloud(x - cw * 0.16, y - ch * 0.5, cw * 0.5, ch * 0.42)
    }
    var branch = function(P, wd, b) { limb(P, ez((g - b) / 0.16), wd * thick, 2.4 * thick, false) }
    branch([[131, 128], [148, 122], [160, 124], [174, 117]], 7, 0.28)
    branch([[111, 102], [92, 102], [78, 96], [64, 98]], 6.5, 0.31)
    branch([[108, 84], [128, 86], [144, 80], [156, 83]], 5, 0.34)
    pad(142, 62, 26, 18, 0.58, true)
    pad(177, 119, 32, 23, 0.42)
    pad(62, 98, 35, 25, 0.45)
    pad(160, 83, 27, 20, 0.49)
    pad(118, 62, 38, 31, 0.42)

    var bl = ez((g - 0.86) / 0.14)
    if (bl > 0.03) {
      var dot = function(u, v, e) {
        return "M" + f(u - e) + " " + f(v) + "a" + f(e) + " " + f(e) + " 0 1 1 " + f(2 * e) + " 0a" + f(e) + " " + f(e) + " 0 1 1 " + f(-2 * e) + " 0Z"
      }
      var spots = [[52, 84, 1], [76, 88, 0.8], [106, 46, 1], [130, 38, 0.8], [142, 54, 1], [170, 70, 0.9], [152, 76, 0.7], [186, 106, 1], [166, 110, 0.75]]
      for (var n = 0; n < spots.length; n++) {
        var x = spots[n][0], y = spots[n][1], r = 3.1 * spots[n][2] * bl
        for (var i = 0; i < 5; i++) {
          var an = i * 1.2566 + n
          o.bloom += dot(x + Math.cos(an) * r, y + Math.sin(an) * r, r * 0.86)
        }
        o.heart += dot(x, y, r * 0.62)
      }
    }
    var leaf = function(x, y, a, l) {
      var c = Math.cos(a), s = Math.sin(a), q = function(u, v) { return f(x + u * c - v * s) + " " + f(y + u * s + v * c) }
      return "M" + q(0, 0) + "C" + q(l * 0.25, -l * 0.4) + " " + q(l * 0.8, -l * 0.34) + " " + q(l, 0)
        + "C" + q(l * 0.75, l * 0.2) + " " + q(l * 0.3, l * 0.2) + " " + q(0, 0) + "Z"
    }
    var z = (12 + 26 * cl(g / 0.25)) * (1 - ez((g - 0.4) / 0.14))
    if (z > 1) o.sprout = leaf(tip[0], tip[1] + 1, -0.6, z) + leaf(tip[0], tip[1] + 1, -2.45, z * 0.86)
    for (var key in o) if (o[key] === "") o[key] = "M0 0"
    return o
  }

  Shape {
    width: 240
    height: 206
    x: (root.width - 240 * root.unit) / 2
    y: root.height - 206 * root.unit
    transform: Scale { xScale: root.unit; yScale: root.unit }
    layer.enabled: true
    layer.samples: 8
    layer.smooth: true
    layer.textureSize: Qt.size(720, 618)

    // Bulan samar di belakang
    BonsaiPart { fillColor: Qt.alpha(Theme.accent, 0.10); d: "M40 96a80 80 0 1 1 160 0a80 80 0 1 1 -160 0Z" }
    BonsaiPart { fillColor: Qt.rgba(0.04, 0.03, 0.07, 0.32); d: "M54 199a66 5 0 1 1 132 0a66 5 0 1 1 -132 0Z" }
    BonsaiPart { fillColor: root.leaf("#335c4c"); d: root.shift(root.art.back) }
    BonsaiPart { fillColor: root.leaf("#6b4638"); d: root.shift(root.art.wood) }
    BonsaiPart { fillColor: root.leaf("#a07458"); d: root.shift(root.art.shine) }
    BonsaiPart { fillColor: root.leaf("#3f6f55"); d: root.shift(root.art.pads) }
    BonsaiPart { fillColor: root.leaf("#62936a"); d: root.shift(root.art.mid) }
    BonsaiPart { fillColor: root.leaf("#93b980"); d: root.shift(root.art.top) }
    BonsaiPart { fillColor: root.leaf("#a5c98a"); d: root.shift(root.art.sprout) }
    BonsaiPart { fillColor: root.leaf("#fff0ea"); d: root.shift(root.art.bloom) }
    BonsaiPart { fillColor: Theme.accent; d: root.shift(root.art.heart) }
    // Lumut dan pot
    BonsaiPart { fillColor: root.leaf("#4f7f58"); d: "M76 171C86 161 102 159 118 160C134 160 154 161 164 171Z" }
    BonsaiPart { fillColor: Qt.darker(Theme.accent, 1.7); d: "M88 197L100 197L98 191L86 191ZM152 197L140 197L142 191L154 191Z" }
    BonsaiPart { fillColor: Qt.darker(Theme.accent, 1.22); d: "M66 176L174 176L165 190C163 192 161 193 159 193L81 193C79 193 77 192 75 190Z" }
    BonsaiPart { fillColor: Theme.accent; d: "M65 169L175 169C180 169 180 177 175 177L65 177C60 177 60 169 65 169Z" }
  }

  // Gambar asli memakai y mulai -8; geser semua titik mutlak ke bawah 8
  function shift(d) {
    return d.replace(/([MLC])([^MLCaZ]+)/g, function(_, cmd, nums) {
      return cmd + nums.trim().split(/[ ,]+/).map(function(v, i) { return i % 2 ? (parseFloat(v) + 8).toFixed(1) : v }).join(" ")
    })
  }
}
