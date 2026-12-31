import QtQuick
import Quickshell
import Quickshell.Wayland
import "../panels"
import "../components"
import "../services"
import ".."

PanelWindow {
  id: bottomBar
  anchors { bottom: true; left: true; right: true }
  implicitHeight: Theme.sideWidth
  color: "transparent"

  property bool isLaunching: false
  property bool isShowing: false

  readonly property real screenW: screen ? screen.width : 1920
  readonly property real screenH: screen ? screen.height : 1080
  readonly property real barX: (screenW - width) / 2

  BezelFill {
    anchors.fill: parent
    originX: bottomBar.barX
    originY: bottomBar.screenH - height
    screenW: bottomBar.screenW
    screenH: bottomBar.screenH
  }

  Rectangle {
    height: 1
    color: Theme.line
    anchors { top: parent.top; left: parent.left; right: parent.right }
    anchors.leftMargin: Theme.sideWidth + Theme.screenRadius - bottomBar.barX
    anchors.rightMargin: anchors.leftMargin
  }

  // Penanda kecil: di sini ada dock
  Rectangle {
    anchors.centerIn: parent
    height: 4
    width: hoverArea.containsMouse ? 72 : 48
    radius: 2
    color: hoverArea.containsMouse ? Theme.accent : Qt.alpha(Theme.text, 0.35)
    Behavior on width { NumberAnimation { duration: Theme.durFast } }
    Behavior on color { ColorAnimation { duration: Theme.durFast } }
  }

  MouseArea {
    id: hoverArea
    anchors.fill: parent
    hoverEnabled: true
    onEntered: {
      hideTimer.stop()
      closeDelayTimer.stop()
      appPopup.visible = true
      isShowing = true
    }
    onExited: hideTimer.restart()
  }

  Timer {
    id: hideTimer
    interval: 300
    onTriggered: {
      if (!popupHover.hovered && !isLaunching) {
        isShowing = false
        closeDelayTimer.start()
      }
    }
  }

  Timer {
    id: closeDelayTimer
    interval: Theme.durPanel
    onTriggered: appPopup.visible = false
  }

  Timer {
    id: resetLaunchTimer
    interval: 600
    onTriggered: {
      bottomBar.isLaunching = false
      hideTimer.restart()
    }
  }

  PopupWindow {
    id: appPopup
    visible: false

    anchor {
      window: bottomBar
      edges: Edges.Top
      rect: Qt.rect((bottomBar.width - appPopup.implicitWidth) / 2 - appPopup.implicitWidth / 2, -appPopup.implicitHeight + 1, appPopup.implicitWidth, 0)
    }

    implicitWidth: listContent.implicitWidth + 40 + 2 * Theme.ear
    implicitHeight: listContent.implicitHeight + 28
    color: "transparent"

    AttachedPanel {
      side: "bottom"
      open: bottomBar.isShowing
      x: Theme.ear
      width: parent.width - 2 * Theme.ear
      height: parent.height
      originX: (bottomBar.screenW - width) / 2
      originY: bottomBar.screenH - Theme.sideWidth + 1 - height
      screenW: bottomBar.screenW
      screenH: bottomBar.screenH

      ListApps {
        id: listContent
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 5
        onAppLaunched: {
          bottomBar.isLaunching = true
          resetLaunchTimer.restart()
        }
      }
    }

    HoverHandler {
      id: popupHover
      onHoveredChanged: {
        if (hovered) { hideTimer.stop(); closeDelayTimer.stop() }
        else hideTimer.restart()
      }
    }
  }
}
