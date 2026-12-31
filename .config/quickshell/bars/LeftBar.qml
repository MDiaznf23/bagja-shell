import QtQuick
import Quickshell
import Quickshell.Wayland
import "../panels"
import "../components"
import "../services"
import ".."

PanelWindow {
  id: leftBar
  anchors { top: true; bottom: true; left: true }
  implicitWidth: Theme.sideWidth
  color: "transparent"

  property bool isShowing: false
  property bool menuVisible: false
  property bool launcherVisible: false

  readonly property real screenW: screen ? screen.width : 1920
  readonly property real screenH: screen ? screen.height : 1080

  function closeMediaPopup() {
    mediaPopup.visible = false
  }

  onMenuVisibleChanged: if (menuVisible) mediaPopup.visible = false
  onLauncherVisibleChanged: if (launcherVisible) mediaPopup.visible = false

  BezelFill {
    anchors.fill: parent
    originY: Theme.barHeight
    screenW: leftBar.screenW
    screenH: leftBar.screenH
  }

  Rectangle {
    width: 1
    color: Theme.line
    anchors { right: parent.right; top: parent.top; bottom: parent.bottom }
    anchors.topMargin: Theme.screenRadius
    anchors.bottomMargin: Theme.sideWidth + Theme.screenRadius
  }

  // Penanda kecil: di sini ada panel media
  Rectangle {
    anchors.centerIn: parent
    width: 4
    height: hoverArea.containsMouse ? 56 : 40
    radius: 2
    color: hoverArea.containsMouse ? Theme.accent : Qt.alpha(Theme.text, 0.35)
    Behavior on height { NumberAnimation { duration: Theme.durFast } }
    Behavior on color { ColorAnimation { duration: Theme.durFast } }
  }

  MouseArea {
    id: hoverArea
    anchors.fill: parent
    hoverEnabled: true

    onEntered: {
      hideTimer.stop()
      closeDelayTimer.stop()
      if (!menuVisible && !launcherVisible) {
        mediaPopup.visible = true
        isShowing = true
      }
    }
    onExited: hideTimer.restart()
  }

  Timer {
    id: hideTimer
    interval: 200
    onTriggered: {
      if (!popupHover.hovered && !mediaContent.showDropdown) {
        isShowing = false
        closeDelayTimer.start()
      }
    }
  }

  Timer {
    id: closeDelayTimer
    interval: Theme.durPanel
    onTriggered: if (!mediaContent.showDropdown) mediaPopup.visible = false
  }

  PopupWindow {
    id: mediaPopup
    visible: false
    onVisibleChanged: if (!visible) leftBar.isShowing = false
    implicitWidth: mediaContent.implicitWidth + Theme.padBar + Theme.pad
    implicitHeight: mediaContent.implicitHeight + 2 * Theme.pad + 2 * Theme.ear
    color: "transparent"

    anchor {
      window: leftBar
      edges: Edges.Right
      rect: Qt.rect(
        -1,
        (leftBar.height - mediaPopup.implicitHeight) / 2 - (mediaPopup.implicitHeight / 2),
        leftBar.implicitWidth,
        mediaPopup.implicitHeight
      )
    }

    AttachedPanel {
      side: "left"
      open: leftBar.isShowing
      y: Theme.ear
      width: parent.width
      height: parent.height - 2 * Theme.ear
      originX: Theme.sideWidth - 1
      originY: Theme.barHeight + (leftBar.height - mediaPopup.implicitHeight) / 2 + Theme.ear
      screenW: leftBar.screenW
      screenH: leftBar.screenH

      Media {
        id: mediaContent
        x: Theme.padBar
        y: Theme.pad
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
