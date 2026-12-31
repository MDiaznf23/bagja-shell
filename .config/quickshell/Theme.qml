pragma Singleton
import QtQuick
import Quickshell

// Satu tempat untuk semua gaya: gradien, warna kartu, font, radius, durasi.
// Semua warna berasal dari colors.json yang ditulis color engine (warnaza atau
// m3wal, termasuk variannya). Di sini hanya gelap-terangnya yang diatur supaya
// teks selalu terbaca.
Singleton {
  id: root

  // ── Yang paling sering ingin diubah ─────────────────────────
  // 0 = satu warna, 1 = paling kuat
  property real gradientStrength: 0.7

  readonly property int barHeight: 34      // tinggi bar atas
  readonly property int sideWidth: 14      // tebal bar kiri, kanan, bawah
  readonly property int ear: 18            // lengkung sambungan bar dan panel
  readonly property int screenRadius: 20   // sudut dalam layar

  // Jarak isi ke tepi panel. Sisi yang menempel ke bar dibuat lebih kecil,
  // karena tebal bar ikut terlihat sebagai jarak; hasilnya semua sisi seimbang.
  readonly property int pad: 20
  readonly property int padBar: pad - sideWidth + 1
  readonly property int padTop: 12

  // Bar atas: satu ukuran untuk semua ikon dan semua teks
  readonly property int barIcon: 16
  readonly property int barText: 12

  readonly property int radiusPanel: 22
  readonly property int radiusCard: 16
  readonly property int radiusItem: 12

  readonly property int durFast: 120
  readonly property int durPanel: 320

  // ── Font ────────────────────────────────────────────────────
  readonly property string font: regular.status === FontLoader.Ready ? regular.name : "sans-serif"
  readonly property string iconFont: "JetBrainsMono Nerd Font"

  // ── Warna ───────────────────────────────────────────────────
  readonly property bool isDark: Colors.isDark
  readonly property var palette: buildPalette(readEngine(), isDark, gradientStrength)
  readonly property color accent:     palette.accent
  readonly property color accentText: palette.accentText
  readonly property color accentBright: palette.accentBright   // untuk layar kunci, di atas gambar gelap
  readonly property color base:       palette.base
  readonly property var stops:        palette.stops
  readonly property bool mono:        palette.mono   // engine memberi warna tanpa rona

  readonly property color text:      palette.text
  readonly property color textMuted: palette.textMuted
  readonly property color textFaint: palette.textFaint
  readonly property color card:      isDark ? Qt.alpha(palette.shade, 0.30) : Qt.rgba(1, 1, 1, 0.42)
  readonly property color cardHover: Qt.alpha(accent, isDark ? 0.18 : 0.22)
  readonly property color track:     Qt.alpha(text, 0.16)
  readonly property color line:      Qt.alpha(text, 0.14)

  // Untuk memeriksa: `qs log` menampilkan engine dan aksen setiap warna berganti
  onPaletteChanged: console.info("Theme: engine=" + Colors.engine + " mode=" + Colors.mode + " accent=" + palette.accent)

  // ── OKLab: jarak antarwarna di sini sebanding dengan yang dilihat mata ──
  function toLab(c) {
    function f(v) { return v <= 0.04045 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4) }
    var r = f(c.r), g = f(c.g), b = f(c.b)
    var l = Math.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b)
    var m = Math.cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b)
    var s = Math.cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b)
    return { L: 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
             a: 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
             b: 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s }
  }
  // Kepekatan dikurangi seperlunya kalau warnanya tidak bisa ditampilkan layar
  function fromLab(L, a, b) {
    for (var k = 1; k >= 0; k -= 0.05) {
      var l = Math.pow(L + (0.3963377774 * a + 0.2158037573 * b) * k, 3)
      var m = Math.pow(L - (0.1055613458 * a + 0.0638541728 * b) * k, 3)
      var s = Math.pow(L - (0.0894841775 * a + 1.2914855480 * b) * k, 3)
      var rgb = [4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
                 -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
                 -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s]
      if (k < 0.03 || (Math.min.apply(null, rgb) >= -0.0005 && Math.max.apply(null, rgb) <= 1.0005)) break
    }
    rgb = rgb.map(function(v) {
      v = Math.max(0, Math.min(1, v))
      return v <= 0.0031308 ? v * 12.92 : 1.055 * Math.pow(v, 1 / 2.4) - 0.055
    })
    return Qt.rgba(rgb[0], rgb[1], rgb[2], 1)
  }
  function turn(a, b) {   // beda rona, 0..180 derajat
    var d = Math.abs(a - b) % 360
    return Math.min(d, 360 - d)
  }

  // Baca hasil engine: warna mana yang dominan dan sepekat apa aslinya.
  // hues = [{ h, C }], dari yang paling dominan
  function readEngine() {
    var d = Colors.d, dark = isDark, i
    function read(key) {
      var c = Qt.color(d[key] || "#808080"), lab = toLab(c)
      return { c: c, L: lab.L, a: lab.a, b: lab.b, C: Math.hypot(lab.a, lab.b),
               h: (Math.atan2(lab.b, lab.a) * 180 / Math.PI + 360) % 360,
               hue: Math.max(0, c.hslHue), chroma: Math.max(c.r, c.g, c.b) - Math.min(c.r, c.g, c.b) }
    }

    if (Colors.engine === "m3" && d["m3primary"] !== undefined) {
      // Material You: kepekatannya ikut varian (monochrome = 0, vibrant = pekat)
      var roles = []
      var names = ["m3primary", "m3tertiary", "m3secondary"]
      for (i = 0; i < 3; i++) {
        var tone = read(names[i]), box = read(names[i] + "Container")
        var C = Math.min(0.72, tone.chroma + box.chroma) * (dark ? 0.135 : 0.075)
        if (i === 0 || (C > 0.012 && roles.every(function(r) { return turn(r.h, tone.h) >= 15 })))
          roles.push({ h: tone.h, C: C })
      }
      var main = read("m3primary")
      return { hues: roles, level: dark ? 0.27 : 0.89, vivid: main, primary: main.c, star: { h: main.h, top: main.C } }
    }

    // Warnaza: gelap memakai terutama warna gelap wallpaper, terang sebaliknya
    var weights = dark ? { dark: 1, mid: 0.8, light: 0.35 } : { light: 1, mid: 0.5, dark: 0.15 }
    var list = [], sum = 0, count = 0
    for (var key in d) {
      var hit = /^(dark|mid|light)\d+$/.exec(key)
      if (!hit) continue
      var e = read(key)
      e.g = hit[1] === (dark ? 'dark' : 'light') ? 1 : hit[1] === 'mid' ? 0.6 : 0.3
      e.w = weights[hit[1]] * Math.min(e.C, 0.08)
      list.push(e)
      if (hit[1] === (dark ? "dark" : "light")) { sum += e.L; count++ }
    }
    var vivid = list.reduce(function(p, q) { return q.chroma > p.chroma ? q : p }, list[0] || read(""))
    // Warna yang nyaris abu-abu tidak dihitung sebagai warna
    var tinted = list.filter(function(e) { return e.C >= 0.010 })
    var total = tinted.reduce(function(t, e) { return t + e.w }, 0)
    var hues = []
    while (hues.length < 4) {
      var best = null
      tinted.forEach(function(e) {
        var near = hues.length ? Math.min.apply(null, hues.map(function(p) { return turn(p.h, e.h) })) : 180
        if (near < 28) return
        var a = 0, b = 0, w = 0, C = 0, top = 0, share = 0
        tinted.forEach(function(o) {
          if (turn(o.h, e.h) > 22) return
          a += o.a / o.C * o.w; b += o.b / o.C * o.w; w += o.w; C += o.C * o.w; top = Math.max(top, o.C)
          share += o.g * Math.min(1, o.C / 0.03)
        })
        // Rona baru harus benar-benar ada di wallpaper, bukan satu titik kecil
        if (hues.length && w < total * 0.07) return
        var score = w * (0.5 + Math.min(near, 90) / 90)
        if (!best || score > best.score)
          best = { score: score, h: (Math.atan2(b, a) * 180 / Math.PI + 360) % 360, C: C / w, top: top, share: share }
      })
      if (!best) break
      hues.push(best)
    }
    if (hues.length === 0) hues.push({ h: 0, C: 0, top: 0 })

    // Aksen: warna yang paling luas di wallpaper. Warna lain hanya menggantikannya kalau di
    // wallpaper memang jauh lebih menyala (misalnya pink di antara ungu gelap).
    var star = hues.reduce(function(p, q) { return q.share > p.share ? q : p })
    hues.forEach(function(p) { if (p.top >= 0.10 && p.top > star.top * 1.6) star = p })
    return { hues: hues, level: count ? sum / count : (dark ? 0.27 : 0.89), vivid: vivid, primary: null, star: star }
  }

  function lum(c) {
    function f(v) { return v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4) }
    return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b)
  }

  // Warna dengan rona h, saturasi s, dan luminans yang persis = target
  function toned(h, s, target) {
    var lo = 0, hi = 1
    for (var i = 0; i < 18; i++) {
      var m = (lo + hi) / 2
      if (lum(Qt.hsla(h, s, m, 1)) < target) lo = m; else hi = m
    }
    return Qt.hsla(h, s, (lo + hi) / 2, 1)
  }

  // Rona dan kepekatan OKLab pada tingkat terang (luminans) tertentu
  function shaded(h, C, target) {
    var lo = 0, hi = 1, a = C * Math.cos(h * Math.PI / 180), b = C * Math.sin(h * Math.PI / 180)
    for (var i = 0; i < 18; i++) {
      var m = (lo + hi) / 2
      if (lum(fromLab(m, a, b)) < target) lo = m; else hi = m
    }
    return fromLab((lo + hi) / 2, a, b)
  }

  function buildPalette(source, dark, strength) {
    var hues = source.hues.slice(), n = hues.length, i
    var mono = source.vivid.chroma < 0.035

    // Urutkan melingkar mulai setelah celah terbesar, rona dingin di kiri atas
    hues.sort(function(a, b) { return a.h - b.h })
    var start = 0, widest = -1
    for (i = 0; i < n; i++) {
      var gap = (hues[i].h - hues[(i + n - 1) % n].h + 360) % 360
      if (gap > widest) { widest = gap; start = i }
    }
    hues = hues.slice(start).concat(hues.slice(0, start))
    function warmth(h) { return Math.cos((h - 55) * Math.PI / 180) }
    if (warmth(hues[0].h) > warmth(hues[n - 1].h)) hues.reverse()

    // Sepekat aslinya, dengan batas atas supaya bezel tidak mencolok
    var cap = dark ? 0.090 : 0.045
    var points = hues.map(function(p) {
      var C = mono ? 0 : Math.min(cap, p.C), r = p.h * Math.PI / 180
      return { a: C * Math.cos(r), b: C * Math.sin(r) }
    })
    var tints = [0, 1, 2, 3].map(function(k) {
      var at = k * (n - 1) / 3, lo = Math.floor(at), hi = Math.min(n - 1, lo + 1), f = at - lo
      return { a: points[lo].a + (points[hi].a - points[lo].a) * f, b: points[lo].b + (points[hi].b - points[lo].b) * f }
    })

    // Terangnya ikut wallpaper, di dalam batas yang membuat teks selalu terbaca.
    // Beda gelap-terang dilebarkan sampai gradiennya terlihat: wallpaper yang
    // warnanya banyak cukup sedikit, yang satu warna lebih lebar.
    var floor = dark ? 0.165 : 0.79, ceil = dark ? 0.365 : 0.965
    var level = Math.max(dark ? 0.245 : 0.87, Math.min(dark ? 0.285 : 0.90, source.level))
    var power = strength / 0.7                       // 70% = takaran bawaan
    var goal = (dark ? 0.135 : 0.115) * power
    function ramp(half) {
      return tints.map(function(t, k) {
        var L = level + (dark ? 1 : -1) * half * (k * 2 / 3 - 1)
        var blend = Math.min(1, power)
        var ma = (tints[0].a + tints[3].a) / 2, mb = (tints[0].b + tints[3].b) / 2
        return fromLab(Math.max(floor, Math.min(ceil, L)), ma + (t.a - ma) * blend, mb + (t.b - mb) * blend)
      })
    }
    function reach(set) {
      var p = toLab(set[0]), q = toLab(set[3])
      return Math.hypot(p.L - q.L, p.a - q.a, p.b - q.b)
    }
    var half = 0.036 * Math.min(1.3, power), out = ramp(half)
    while (reach(out) < goal && half < 0.11) { half += 0.004; out = ramp(half) }

    var r = 0, g = 0, b = 0
    out.forEach(function(c) { r += c.r / 4; g += c.g / 4; b += c.b / 4 })

    // Aksen: primary dari m3wal dipakai apa adanya kalau cukup kontras. Dari
    // warnaza: terangnya diatur supaya terlihat, kepekatannya tetap dekat dengan
    // aslinya, jadi cokelat kusam tidak berubah menjadi kuning menyala.
    var star = source.star
    var rich = mono ? 0 : Math.max(0.045, Math.min(0.135, star.top * 1.3))
    var acc = source.primary
    if (acc === null || (dark ? lum(acc) < 0.45 : lum(acc) > 0.10))
      acc = shaded(star.h, rich, dark ? 0.52 : 0.085)

    var hue = Math.max(0, acc.hslHue)
    var tint = mono ? 0 : Math.min(0.20, star.top * 2)
    return {
      stops: out,
      base: Qt.rgba(r, g, b, 1),
      mono: mono,
      accent: acc,
      accentText: dark ? toned(hue, Math.min(0.55, rich * 5), 0.012) : Qt.color("#ffffff"),
      bright:    toned(hue, tint, 0.89),
      accentBright: dark ? acc : shaded(star.h, rich, 0.52),
      text:      toned(hue, tint, dark ? 0.89 : 0.012),
      textMuted: toned(hue, tint, dark ? 0.66 : 0.055),
      textFaint: toned(hue, tint, dark ? 0.39 : 0.135),
      shade:     toned(hue, tint, 0.003)
    }
  }

  // ── Terjemahan nama warna lama di Colors.qml ke gaya baru ───
  function pick(key) {
    if (/_gradient\d+$|^shadow$|^scrim$/.test(key)) return undefined
    // Layar kunci selalu di atas gambar yang digelapkan, jadi teksnya selalu terang
    if (key === "lock_text") return palette.bright
    if (/^error/.test(key)) return isDark ? "#ff8a78" : "#a32a20"
    if (key === "gauge_warning") return isDark ? "#f3b75a" : "#8a5200"
    if (key === "gauge_critical") return isDark ? "#ff8a78" : "#a32a20"
    if (/^background$|^background_variant/.test(key)) return base
    if (/^(toast|context_menu|media_dropdown|remove_menu|drag_visual|wallpaper_placeholder)_bg$/.test(key)) return base
    if (/^(outline|outline_variant|divider|ws_divider)$/.test(key)) return line
    if (/^text$/.test(key)) return text
    if (/^(text_variant1|text_variant7|text_on_container|icon_on_container)$/.test(key)) return textMuted
    if (/^(text_variant[2-6]|header_title|arc_color|gauge_normal)$/.test(key)) return accent
    if (/^text_(hour|minute)$/.test(key)) return text
    if (/^text_(dots|date)$/.test(key)) return textMuted
    if (/^container_level_2$/.test(key)) return accent
    if (/^(container_level|circle_arc)/.test(key)) return card
    if (/^calendar_today_text$/.test(key)) return accentText
    if (/^calendar_today_bg$/.test(key)) return accent
    if (/^calendar_muted_text$/.test(key)) return textFaint

    // Baris daftar yang terpilih: latar lembut, teks tetap terang
    if (/^(launcher_item|session_item|audio_item|ws_card|wallpaper_item)_active_bg$|^category_selected$/.test(key)) return cardHover
    if (/^(audio_item|power_item)_active_label$|^power_item_active_label$/.test(key)) return text
    if (/^audio_item_active_icon$|_icon_connected$|_status_connected$|connected_text$/.test(key)) return accent

    // Hover
    if (/_(text|icon)_hovered$/.test(key)) return accentText
    if (/^(pwd_connect|snapshot_save|notif_popup_action)_hovered$/.test(key)) return Qt.lighter(accent, 1.08)
    if (/hovered$/.test(key)) return cardHover

    // Tidak aktif
    if (/inactive/.test(key)) return /border/.test(key) ? line : /(bg|btn_inactive)$/.test(key) ? card : textMuted

    // Slider dan progres
    if (/(track_bg|background_arc|remaining)$/.test(key)) return track
    if (/(track_fill|handle|handle_pressed|progress_wave|_running)$/.test(key)) return accent

    // Aktif
    if (/_(active_bg|btn_active|connect_bg|save_bg|key_bg)$/.test(key)) return accent
    if (/_(active_text|active_icon|icon_active|connect_text|save_text|selected_text|selected)$/.test(key)) return accentText
    if (/(selection|dot|dot_playing|status_playing|status_active|workspace_active|workspace_text_active|player_active)$/.test(key)) return accent
    if (/(active_border|key_border|drop_border|toast_border|search_border)$/.test(key)) return accent
    if (/border$/.test(key)) return line
    if (/_bg$/.test(key)) return card
    if (/^scrollbar_thumb$/.test(key)) return textFaint
    if (/^scrollbar_track$/.test(key)) return "transparent"
    if (/toggle_knob$/.test(key)) return text

    // Teks dan ikon
    if (/(_time|_time_grouped|_desc|_count|_count_text|_hint_text|_placeholder|_body|_other|_stopped|_paired|_processing|_disconnected|_empty_text|_more_text|_app_desc)$/.test(key)) return textMuted
    if (/^(notif_app_name|notif_popup_app_name|osd_icon|osd_brightness_icon|search_icon|notif_icon|session_back_icon|launcher_back_icon)$/.test(key)) return accent
    return text
  }

  FontLoader { id: regular; source: "file://" + Quickshell.shellDir + "/assets/fonts/PlusJakartaSans_400Regular.ttf" }
  FontLoader { source: "file://" + Quickshell.shellDir + "/assets/fonts/PlusJakartaSans_500Medium.ttf" }
  FontLoader { source: "file://" + Quickshell.shellDir + "/assets/fonts/PlusJakartaSans_600SemiBold.ttf" }
  FontLoader { source: "file://" + Quickshell.shellDir + "/assets/fonts/PlusJakartaSans_700Bold.ttf" }
}
