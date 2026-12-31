import QtQuick
import QtQuick.Shapes
import ".."

// Satu gradien seukuran layar. originX/originY = posisi item di layar,
// jadi setiap potongan otomatis menampilkan warna sesuai tempatnya.
LinearGradient {
  property real originX: 0
  property real originY: 0
  property real screenW: 1920
  property real screenH: 1080

  x1: screenW * 0.083 - originX
  y1: -screenH * 0.074 - originY
  x2: screenW * 0.917 - originX
  y2: screenH * 1.074 - originY

  GradientStop { position: 0.0;  color: Theme.stops[0] }
  GradientStop { position: 0.4;  color: Theme.stops[1] }
  GradientStop { position: 0.74; color: Theme.stops[2] }
  GradientStop { position: 1.0;  color: Theme.stops[3] }
}
