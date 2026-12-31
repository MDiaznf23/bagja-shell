import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import "../components"
import ".."

// Empat lengkung di sudut dalam layar, memakai gradien yang sama dengan bar
QtObject {
  id: root
  property var targetScreen: null

  property var topLeft: BezelCorner { screen: root.targetScreen }
  property var topRight: BezelCorner { screen: root.targetScreen; atRight: true }
  property var bottomLeft: BezelCorner { screen: root.targetScreen; atBottom: true }
  property var bottomRight: BezelCorner { screen: root.targetScreen; atRight: true; atBottom: true }
}
