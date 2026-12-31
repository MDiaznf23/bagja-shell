import QtQuick
import Quickshell.Io
import QtQuick.Layouts 
import Quickshell
import Qt5Compat.GraphicalEffects
import Quickshell.Wayland
import Quickshell.Services.SystemTray
import "../services"
import "../tooltips"
import "../components"
import ".."

PanelWindow {
  id: topBar
  signal toggleClicked()
  signal menuClicked()
  signal panelClicked()
  signal notificationClicked()
  signal weatherHovered()
  signal weatherUnhovered()
  signal clipboardClicked()
  property bool isOpen: false
  property bool isMenuOpen: false
  property bool anyPanelOpen: false
  anchors { top: true; left: true; right: true }
  implicitHeight: Theme.barHeight
  readonly property real screenW: screen ? screen.width : 1920
  readonly property real screenH: screen ? screen.height : 1080
  color: "transparent"
  property int borderHeight: 1

  // Tooltip tepat di bawah tombolnya
  function showTip(show, item, popup, content, hideTimer) {
    if (show && !anyPanelOpen) {
      var right = item.mapToItem(topPanel, item.width, 0).x
      var half = (popup.implicitWidth + item.width) / 2
      // Tetap di antara kedua lengkung sudut layar
      var edge = Theme.sideWidth + Theme.screenRadius
      var left = Math.max(edge, Math.min(right - half, topBar.width - edge - popup.implicitWidth))
      popup.globalAnchorX = left + half
      content.tooltipStart = left / topBar.width
      content.tooltipEnd = (left + popup.implicitWidth) / topBar.width
      hideTimer.stop()
      popup.visible = true
      popup.isShowing = true
    } else {
      popup.isShowing = false
      hideTimer.restart()
    }
  }

  Timer {
    id: batteryHideTimer
    interval: 240
    onTriggered: batteryPopup.visible = false
  }

  Timer {
    id: btHideTimer
    interval: 240
    onTriggered: btPopup.visible = false
  }

  Timer {
    id: weatherHideTimer
    interval: 240
    onTriggered: weatherPopup.visible = false
  }

  Timer {
    id: wifiHideTimer
    interval: 240
    onTriggered: wifiPopup.visible = false
  }

  // Background 
  Item {
    id: topPanel
    anchors.fill: parent

    BezelFill {
      anchors.fill: parent
      screenW: topBar.screenW
      screenH: topBar.screenH
    }

    Rectangle {
      height: topBar.borderHeight
      color: Theme.line
      anchors { bottom: parent.bottom; left: parent.left; right: parent.right }
      anchors.leftMargin: Theme.sideWidth + Theme.screenRadius
      anchors.rightMargin: Theme.sideWidth + Theme.screenRadius
    }

    RowLayout {
      anchors.fill: parent
      anchors.leftMargin: 20
      anchors.rightMargin: 20
      spacing: 14

      Item {
        width: 20; height: 20

        Image {
          id: iconImg
          anchors.fill: parent
          source: Qt.resolvedUrl(Quickshell.shellDir + "/assets/CachyOS.svg")
          sourceSize.width: 20
          sourceSize.height: 20
          visible: false
        }

        ColorOverlay {
          anchors.fill: iconImg
          source: iconImg
          color: Colors.text_variant2
        }

        MouseArea {
          anchors.fill: parent
          cursorShape: Qt.PointingHandCursor
          onClicked: topBar.menuClicked()
        }
      }

      RowLayout {
        spacing: 4

        Rectangle {
          id: workspaceRect
          Layout.alignment: Qt.AlignVCenter
          Layout.preferredWidth: workspaceLayout.width + 10 
          height: 20
          color: "transparent"
          radius: 14
          
          property var workspaceList: []

          Process {
            id: workProc
            running: true
            command: ["bash", Quickshell.shellDir + "/scripts/get-workspaces.sh"]
            
            stdout: SplitParser {
              onRead: function(data) {
                try {
                  if (data.trim() !== "") {
                    var newList = JSON.parse(data).sort((a, b) => a.id - b.id)
                    if (JSON.stringify(newList) !== JSON.stringify(workspaceRect.workspaceList)) {
                      workspaceRect.workspaceList = newList
                    }
                  }
                } 
                catch(e) {
                  console.log("JSON Error: " + e)
                }
              }
            } 
          }

          RowLayout {
            id: workspaceLayout
            anchors.centerIn: parent
            spacing: 7 

            Repeater {
              id: workspaceRepeater
              model: workspaceRect.workspaceList

              Item {
                id: workspaceItem
                width: hasApp ? (appRow.width + 10) : (modelData.focused ? 24 : 8)
                height: 14

                property var workspaceData: modelData 
                property bool isFocused: modelData.focused
                property bool hasApp: modelData.apps && modelData.apps.length > 0

                property int offset: 0
                property int maxVisible: 3
                property var visibleApps: {
                  var all = workspaceData.apps
                  if (!all || all.length <= maxVisible) return all ?? []
                  var result = []
                  for (var i = 0; i < maxVisible; i++) {
                      result.push(all[(offset + i) % all.length])
                  }
                  return result
                }

                Timer {
                  interval: 5000
                  running: workspaceItem.workspaceData.apps && workspaceItem.workspaceData.apps.length > workspaceItem.maxVisible
                  repeat: true
                  onTriggered: workspaceItem.offset = (workspaceItem.offset + 1) % workspaceItem.workspaceData.apps.length
                }

                Rectangle{
                  anchors.fill: appRow
                  anchors.topMargin: -3
                  anchors.bottomMargin: -3
                  anchors.leftMargin: -5 
                  anchors.rightMargin: -5
                  radius: 14
                  visible: parent.hasApp

                  color: workspaceItem.isFocused 
                  ? Qt.alpha(Theme.accent, 0.30)
                  : Theme.card
                  Behavior on color { ColorAnimation { duration: 200 } }
                }

                Row {
                  id: appRow
                  anchors.centerIn: parent
                  spacing: 3 
                  visible: parent.hasApp

                  Repeater {
                    model: workspaceItem.visibleApps

                    Image {
                      width: 14
                      height: 14
                      fillMode: Image.PreserveAspectFit
                      smooth: true
                      sourceSize: Qt.size(14, 14)
                      source: {
                        var cls = modelData.class.toLowerCase()

                        var entry = DesktopEntries.heuristicLookup(cls)

                        if (!entry) {
                          var all = DesktopEntries.applications.values
                          for (var i = 0; i < all.length; i++) {
                            if (all[i].name.toLowerCase() === cls || all[i].id.toLowerCase() === cls) {
                              entry = all[i]
                              break
                            }
                          }
                        }

                        if (!entry || !entry.icon) {
                          var steamMatch = cls.match(/^steam_app_(\d+)$/)
                          if (steamMatch) {
                            var appId = steamMatch[1]
                            var all2 = DesktopEntries.applications.values
                            for (var j = 0; j < all2.length; j++) {
                              if (all2[j].execString && all2[j].execString.indexOf("rungameid/" + appId) !== -1) {
                                entry = all2[j]
                                break
                              }
                            }
                          }
                        }

                        if (entry && entry.icon) {
                          if (entry.icon.charAt(0) === "/") {
                            return "file://" + entry.icon
                          }
                          var path = Quickshell.iconPath(entry.icon, true)
                          if (path) return path
                        }

                        var path2 = Quickshell.iconPath(cls, true)
                        if (path2) return path2

                        return Qt.resolvedUrl(Quickshell.shellDir + "/assets/error.png")
                      }
                      opacity: workspaceItem.isFocused ? 1.0 : 0.5
                      Behavior on opacity { NumberAnimation { duration: 300 } }
                    }          
                  }
                }

                Rectangle {
                  anchors.centerIn: parent
                  width: modelData.focused ? 24 : 7
                  height: 7
                  radius: 3.5
              
                  visible: !parent.hasApp 

                  color: modelData.focused 
                    ? Theme.accent
                    : Qt.alpha(Theme.text, 0.45)
              
                  Behavior on width { NumberAnimation { duration: 200 } }
                  Behavior on color { ColorAnimation { duration: 200 } }
                }

                MouseArea {
                  anchors.fill: parent
                  hoverEnabled: true
                  onClicked: {
                    Compositor.focusWorkspace(modelData.id)
                  }
                }
              } 
            }
          }
        }

      }

      BarItem {
        id: weatherRow
        Layout.alignment: Qt.AlignVCenter
        icon: StateGlobals.weatherIconSource
        label: StateGlobals.weatherText
        interactive: false
        onHoveredChanged: topBar.showTip(hovered && !topBar.isOpen && !topBar.isMenuOpen, weatherRow, weatherPopup, weatherContent, weatherHideTimer)
      }

      Text {
        id: windowTitle
        Layout.maximumWidth: Math.max(0, Math.min(240, topBar.width / 2 - centerWidget.width / 2 - x - 24))
        Layout.alignment: Qt.AlignVCenter
        text: "Desktop"
        color: Theme.textMuted
        font.weight: Font.Medium
        elide: Text.ElideRight
        maximumLineCount: 1
        font.family: Theme.font
        font.pixelSize: 12

        Process {
          command: ["bash", Quickshell.shellDir + "/scripts/xwindow-clickable.sh"]
          running: true
          stdout: SplitParser {
            onRead: (data) => { windowTitle.text = data }
          }
        }
      }

      // Spacer
      Item { 
        Layout.fillWidth: true 
      }

      Row {
        id: trayRow
        spacing: 8
        Layout.alignment: Qt.AlignVCenter

        property int minVisible: 3
        property int maxVisible: 5
        property bool expanded: false
        property int offset: 0

        property var visibleItems: {
          var all = SystemTray.items.values
          if (!all || all.length === 0) return []
          if (!expanded) return all.slice(0, minVisible)
          if (all.length <= maxVisible) return all
          var result = []
          for (var i = 0; i < maxVisible; i++) {
              result.push(all[(offset + i) % all.length])
          }
          return result
        }

        // left : expand (default) or scroll left (expanded)
        Item {
          width: SystemTray.items.values.length > trayRow.minVisible ? 18 : 0
          height: 16
          clip: true

          SvgIcon {
            anchors.centerIn: parent
            source: Icons.url("chevron-left")
            size: 14
            color: trayRow.expanded ? Colors.text_variant2 : Colors.text
          }

          MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
              if (!trayRow.expanded) {
                trayRow.expanded = true
                trayRow.offset = 0
              } 
              else {
                var all = SystemTray.items.values
                trayRow.offset = (trayRow.offset - 1 + all.length) % all.length
              }
            }
          }
        }

        // Icons
        Repeater {
          model: trayRow.visibleItems

          Item {
            width: 16
            height: 16
            clip: true

            property var trayItem: modelData

            Image {
              id: trayIcon
              anchors.centerIn: parent
              width: 16
              height: 16
              source: parent.trayItem ? parent.trayItem.icon : ""
              fillMode: Image.PreserveAspectFit
              smooth: true
              sourceSize: Qt.size(32, 32)
              cache: false
              asynchronous: true
              onStatusChanged: {
                if (status === Image.Error && parent.trayItem) {
                  var fallback = Quickshell.iconPath(parent.trayItem.id ?? "", true)
                  if (fallback) source = fallback
                }
              }
              Timer {
                id: retryTimer
                interval: 300
                onTriggered: {
                  trayIcon.source = ""
                  trayIcon.source = parent.parent.trayItem ? parent.parent.trayItem.icon : ""
                }
              }
            }

            MouseArea {
              anchors.fill: parent
              acceptedButtons: Qt.LeftButton | Qt.RightButton
              onClicked: (mouse) => {
                if (mouse.button === Qt.RightButton) modelData.display()
                else modelData.activate()
              }
            }
          }
        }

        // for collapse
        Item {
          width: trayRow.expanded ? 18 : 0
          height: 16
          clip: true

          SvgIcon {
            anchors.centerIn: parent
            source: Icons.url("chevron-right")
            size: 14
            color: Colors.text
          }

          MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                trayRow.expanded = false
                trayRow.offset = 0
            }
          }
        }
      }

      Row {
        spacing: 2
        Layout.alignment: Qt.AlignVCenter
        Layout.rightMargin: -7

        BarItem {
          id: wifiRect
          icon: StateGlobals.wifiIconSource
          backIcon: StateGlobals.wifiConnected ? Icons.url("wifi") : ""
          interactive: false
          onHoveredChanged: topBar.showTip(hovered && !topBar.isOpen, wifiRect, wifiPopup, wifiTooltipContent, wifiHideTimer)
        }
        BarItem {
          id: batteryRect
          icon: StateGlobals.batIconSource
          label: StateGlobals.batDesc
          interactive: false
          onHoveredChanged: topBar.showTip(hovered, batteryRect, batteryPopup, batteryTooltipContent, batteryHideTimer)
        }
        BarItem {
          id: btRect
          icon: BluetoothService.iconSource
          interactive: false
          onHoveredChanged: topBar.showTip(hovered, btRect, btPopup, btTooltipContent, btHideTimer)
        }
        BarItem { icon: Icons.url("clipboard"); onClicked: topBar.clipboardClicked() }
        BarItem { icon: Icons.url("bell"); onClicked: topBar.notificationClicked() }
        BarItem { icon: StateGlobals.volIconSource; onClicked: topBar.panelClicked() }
        BarItem { icon: Icons.url("menu"); onClicked: topBar.panelClicked() }
      }
    }

    Rectangle {
      id: centerWidget
      anchors.centerIn: parent
      width: clockRow.implicitWidth + 28
      height: 26
      radius: 13
      color: clockArea.containsMouse || topBar.isOpen ? Theme.card : "transparent"
      Behavior on color { ColorAnimation { duration: Theme.durFast } }

      Row {
        id: clockRow
        anchors.centerIn: parent
        spacing: 10
        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: Qt.formatDate(StateGlobals.clockDate, "ddd d MMM")
          color: Theme.text
          font.family: Theme.font
          font.pixelSize: 13
          font.weight: Font.Medium
        }
        Rectangle {
          anchors.verticalCenter: parent.verticalCenter
          width: 1
          height: 12
          color: Qt.alpha(Theme.text, 0.35)
        }
        Text {
          id: clock
          anchors.verticalCenter: parent.verticalCenter
          text: Qt.formatTime(StateGlobals.clockDate, "HH:mm")
          color: Theme.text
          font.family: Theme.font
          font.pixelSize: 13
          font.weight: Font.Medium
        }
      }

      MouseArea {
        id: clockArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: topBar.toggleClicked()
      }
    }
  }

  PopupWindow {
    id: wifiPopup
    visible: false
    property bool isShowing: false
    property real anchorX: 0
    property real globalAnchorX: 0

    anchor {
      window: topBar
      edges: Edges.Bottom
      rect: Qt.rect(
        wifiPopup.globalAnchorX - (wifiPopup.implicitWidth / 2 + wifiRect.width / 2 ),
        0,
        0,
        topBar.implicitHeight - topBar.borderHeight
      )
    }

    implicitWidth: wifiTooltipContent.implicitWidth + 28
    implicitHeight: wifiTooltipContent.implicitHeight
    color: "transparent"

    Item {
      anchors.fill: parent

      WifiTooltip {
        id: wifiTooltipContent
        open: wifiPopup.isShowing
        screenW: topBar.screenW
        screenH: topBar.screenH
        anchors.centerIn: parent
        
      }
    }
  }

  PopupWindow {
    id: weatherPopup
    visible: false
    property bool isShowing: false
    property real globalAnchorX: 0

    anchor {
      window: topBar
      edges: Edges.Bottom
      rect: Qt.rect(
        weatherPopup.globalAnchorX - (weatherPopup.implicitWidth + weatherRow.width) / 2,
        0,
        0,
        topBar.implicitHeight - topBar.borderHeight
      )
    }

    implicitWidth: weatherContent.implicitWidth + 28
    implicitHeight: weatherContent.implicitHeight
    color: "transparent"

    Item {
      id: animatedContainer
      anchors.fill: parent

      WeatherTooltip {
        id: weatherContent
        open: weatherPopup.isShowing
        screenW: topBar.screenW
        screenH: topBar.screenH
        anchors.centerIn: parent
      }
    }
  } 

  PopupWindow {
    id: batteryPopup
    visible: false
    property bool isShowing: false
    property real anchorX: 0
    property real globalAnchorX: 0

    anchor {
      window: topBar
      edges: Edges.Bottom
      rect: Qt.rect(
        batteryPopup.globalAnchorX - (batteryPopup.implicitWidth / 2 + batteryRect.width / 2 ),
        0,
        0,
        topBar.implicitHeight - topBar.borderHeight
      )
    }

    implicitWidth: batteryTooltipContent.implicitWidth + 28
    implicitHeight: batteryTooltipContent.implicitHeight
    color: "transparent"

    Item {
      anchors.fill: parent

      BatteryTooltip {
        id: batteryTooltipContent
        open: batteryPopup.isShowing
        screenW: topBar.screenW
        screenH: topBar.screenH
        anchors.centerIn: parent
      }
    }
  }

  PopupWindow {
    id: btPopup
    visible: false
    property bool isShowing: false
    property real globalAnchorX: 0

    anchor {
      window: topBar
      edges: Edges.Bottom
      rect: Qt.rect(
        btPopup.globalAnchorX - (btPopup.implicitWidth / 2 + btRect.width / 2),
        0,
        0,
        topBar.implicitHeight - topBar.borderHeight
      )
    }

    implicitWidth: btTooltipContent.implicitWidth + 28
    implicitHeight: btTooltipContent.implicitHeight
    color: "transparent"

    Item {
      anchors.fill: parent

      BluetoothTooltip {
        id: btTooltipContent
        open: btPopup.isShowing
        screenW: topBar.screenW
        screenH: topBar.screenH
        anchors.centerIn: parent
      }
    }
  }
}
