import QtQuick
import ".."

// Grafik area kecil untuk riwayat 0..100
Canvas {
  id: root
  property var values: []
  property int slots: 30
  property color tint: Theme.accent
  onValuesChanged: requestPaint()
  onTintChanged: requestPaint()
  onWidthChanged: requestPaint()
  onVisibleChanged: if (visible) requestPaint()

  onPaint: {
    var ctx = getContext("2d")
    ctx.reset()
    var n = values.length
    if (n === 0) return
    // Ikuti sudut bawah kartu
    var r = Theme.radiusCard
    ctx.beginPath()
    ctx.moveTo(0, 0)
    ctx.lineTo(width, 0)
    ctx.lineTo(width, height - r)
    ctx.arcTo(width, height, width - r, height, r)
    ctx.lineTo(r, height)
    ctx.arcTo(0, height, 0, height - r, r)
    ctx.closePath()
    ctx.clip()

    var step = width / (slots - 1), h = height - 3
    var px = function(i) { return width - (n - 1 - i) * step }
    var py = function(i) { return 2 + h * (1 - Math.max(0, Math.min(100, values[i])) / 100) }
    function trace() {
      if (n === 1) { ctx.moveTo(0, py(0)); ctx.lineTo(width, py(0)); return }
      ctx.moveTo(px(0), py(0))
      for (var i = 1; i < n; i++) {
        var mx = (px(i - 1) + px(i)) / 2
        ctx.bezierCurveTo(mx, py(i - 1), mx, py(i), px(i), py(i))
      }
    }
    var fill = ctx.createLinearGradient(0, 0, 0, height)
    fill.addColorStop(0, Qt.alpha(tint, 0.38))
    fill.addColorStop(1, Qt.alpha(tint, 0.02))
    ctx.beginPath()
    trace()
    ctx.lineTo(width, height)
    ctx.lineTo(n === 1 ? 0 : px(0), height)
    ctx.closePath()
    ctx.fillStyle = fill
    ctx.fill()
    ctx.beginPath()
    trace()
    ctx.lineWidth = 2
    ctx.lineJoin = "round"
    ctx.strokeStyle = tint
    ctx.stroke()
  }
}
