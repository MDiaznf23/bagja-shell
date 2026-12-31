import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import "../services"
import "../components"
import ".."

PanelWindow {
  id: root

  anchors { top: true; bottom: true; left: true; right: true }
  margins { top: Theme.barHeight - 1 }
  color: "transparent"

  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

  signal requestClose()
  signal requestPowerMenu()

  property bool isShowing: false
  property string category: "Pinned"
  property var pinned: []
  property bool navigating: false   // sorotan hanya muncul saat memakai keyboard

  readonly property var categoryNames: ({
    AudioVideo: "Multimedia", Audio: "Multimedia", Video: "Multimedia",
    Development: "Development", Education: "Education", Game: "Games",
    Graphics: "Graphics", Network: "Internet", Office: "Office",
    Science: "Science", Settings: "Settings", System: "System", Utility: "Accessories"
  })

  // Semua aplikasi, tanpa duplikat, urut nama
  readonly property var apps: {
    var seen = {}, list = []
    var all = DesktopEntries.applications.values
    for (var i = 0; i < all.length; i++) {
      var app = all[i]
      if (!app || !app.name) continue
      var key = app.id || app.name
      if (seen[key]) continue
      seen[key] = true
      list.push(app)
    }
    return list.sort((a, b) => a.name.localeCompare(b.name))
  }

  function categoryOf(app) {
    var cats = app.categories || []
    if (cats.indexOf("X-WayDroid-App") !== -1) return "WayDroid"
    for (var i = 0; i < cats.length; i++)
      if (categoryNames[cats[i]]) return categoryNames[cats[i]]
    return "Other"
  }

  readonly property var categories: {
    var found = {}
    apps.forEach(a => found[categoryOf(a)] = true)
    return ["Pinned", "All apps"].concat(Object.keys(found).sort())
  }

  readonly property var shownApps: {
    var q = searchInput.text.trim().toLowerCase()
    if (q !== "")
      return apps.filter(a => a.name.toLowerCase().includes(q)
        || (a.genericName || "").toLowerCase().includes(q)
        || (a.comment || "").toLowerCase().includes(q))
        .sort((a, b) => b.name.toLowerCase().startsWith(q) - a.name.toLowerCase().startsWith(q))
    if (category === "All apps") return apps
    if (category === "Pinned")
      return pinned.map(p => apps.find(a => a.id === p || a.icon === p)
        || apps.find(a => (a.id || "").toLowerCase().includes(String(p).toLowerCase()))).filter(a => a)
    return apps.filter(a => categoryOf(a) === category)
  }

  function iconFor(app) {
    if (!app || !app.icon) return "image://icon/application-x-executable"
    if (app.icon.startsWith("/")) return "file://" + app.icon
    return Quickshell.iconPath(app.icon, true) || "file://" + Quickshell.shellDir + "/assets/error.png"
  }

  function launch(app) {
    if (!app) return
    app.execute()
    root.requestClose()
  }

  Timer {
    id: showTimer
    interval: 16
    onTriggered: root.isShowing = true
  }

  onVisibleChanged: {
    isShowing = false
    contextMenu.visible = false
    if (visible) {
      searchInput.text = ""
      navigating = false
      loadPinned.running = true
      showTimer.start()
      Qt.callLater(() => searchInput.forceActiveFocus())
    }
  }

  Process {
    id: loadPinned
    command: ["python3", Quickshell.shellDir + "/scripts/app_manager.py", "export"]
    stdout: SplitParser {
      onRead: data => { try { root.pinned = JSON.parse(data.trim()) } catch (e) {} }
    }
  }

  // Klik di luar menu menutupnya
  MouseArea {
    anchors.fill: parent
    onClicked: contextMenu.visible ? contextMenu.visible = false : root.requestClose()
  }

  AttachedPanel {
    id: panel
    side: "topLeft"
    open: root.isShowing
    x: Theme.sideWidth - 1
    width: 600
    height: 470
    originX: x
    originY: Theme.barHeight - 1
    screenW: root.width
    screenH: root.height + Theme.barHeight - 1

    ColumnLayout {
      anchors.fill: parent
      anchors.leftMargin: Theme.padBar
      anchors.rightMargin: Theme.pad
      anchors.topMargin: Theme.padTop
      anchors.bottomMargin: Theme.pad
      spacing: 14

      // Pencarian
      Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 44
        radius: 22
        color: Theme.card
        border.width: 1
        border.color: searchInput.text !== "" ? Theme.accent : "transparent"

        SvgIcon {
          x: 18
          anchors.verticalCenter: parent.verticalCenter
          source: Icons.url("search")
          size: 17
          color: Theme.textMuted
        }

        TextInput {
          id: searchInput
          anchors.fill: parent
          anchors.leftMargin: 48
          anchors.rightMargin: 18
          verticalAlignment: TextInput.AlignVCenter
          clip: true
          color: Theme.text
          selectionColor: Theme.accent
          selectedTextColor: Theme.accentText
          font.family: Theme.font
          font.pixelSize: 14
          onTextChanged: {
            root.navigating = text !== ""
            grid.currentIndex = 0
          }

          Keys.onPressed: event => {
            var n = grid.count, i = grid.currentIndex
            if (event.key === Qt.Key_Escape) {
              if (text !== "") text = ""
              else root.requestClose()
            } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
              if (root.navigating) root.launch(root.shownApps[Math.max(0, i)])
            } else if (n > 0 && (event.key === Qt.Key_Down || event.key === Qt.Key_Up || event.key === Qt.Key_Tab)) {
              if (!root.navigating) { root.navigating = true; grid.currentIndex = 0 }
              else if (event.key === Qt.Key_Down) grid.currentIndex = Math.min(n - 1, i + 4)
              else if (event.key === Qt.Key_Up) grid.currentIndex = Math.max(0, i - 4)
              else grid.currentIndex = (i + 1) % n
            } else return
            event.accepted = true
          }

          Text {
            anchors.fill: parent
            verticalAlignment: Text.AlignVCenter
            visible: searchInput.text === ""
            text: "Search apps"
            color: Theme.textMuted
            font.family: Theme.font
            font.pixelSize: 14
          }
        }
      }

      RowLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: 18

        // Kategori
        ListView {
          id: catList
          Layout.preferredWidth: 146
          Layout.fillHeight: true
          clip: true
          spacing: 2
          model: root.categories
          boundsBehavior: Flickable.StopAtBounds

          delegate: Rectangle {
            required property string modelData
            readonly property bool active: searchInput.text === "" && root.category === modelData
            width: catList.width
            height: 38
            radius: Theme.radiusItem
            color: active ? Theme.card : catArea.containsMouse ? Theme.cardHover : "transparent"
            Text {
              x: 14
              width: parent.width - 28
              anchors.verticalCenter: parent.verticalCenter
              elide: Text.ElideRight
              text: modelData
              color: parent.active ? Theme.accent : Theme.text
              font.family: Theme.font
              font.pixelSize: 13
              font.weight: parent.active ? Font.DemiBold : Font.Normal
            }
            MouseArea {
              id: catArea
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onClicked: {
                contextMenu.visible = false
                searchInput.text = ""
                root.category = modelData
                grid.positionViewAtBeginning()
              }
            }
          }
        }

        // Aplikasi
        Item {
          Layout.fillWidth: true
          Layout.fillHeight: true

          GridView {
            id: grid
            anchors.fill: parent
            clip: true
            cellWidth: Math.floor(width / 4)
            cellHeight: 98
            boundsBehavior: Flickable.StopAtBounds
            model: root.shownApps
            onContentYChanged: contextMenu.visible = false

            ScrollBar.vertical: ScrollBar {
              policy: ScrollBar.AsNeeded
              visible: size < 1
              contentItem: Rectangle { implicitWidth: 3; radius: 1.5; color: Theme.textFaint; opacity: parent.active ? 0.8 : 0.3 }
            }

            delegate: Item {
              id: cell
              required property var modelData
              required property int index
              width: grid.cellWidth
              height: grid.cellHeight

              Rectangle {
                id: tile
                readonly property bool selected: root.navigating && grid.currentIndex === cell.index
                width: 54; height: 54
                radius: 17
                y: 4
                anchors.horizontalCenter: parent.horizontalCenter
                color: cellArea.containsMouse || selected ? Theme.cardHover : Theme.card
                border.width: selected ? 1 : 0
                border.color: Theme.accent
                scale: cellArea.pressed ? 0.94 : 1
                Behavior on color { ColorAnimation { duration: Theme.durFast } }
                Behavior on scale { NumberAnimation { duration: Theme.durFast } }
                Image {
                  id: appIcon
                  anchors.centerIn: parent
                  width: 34; height: 34
                  sourceSize: Qt.size(68, 68)
                  source: root.iconFor(cell.modelData)
                  fillMode: Image.PreserveAspectFit
                  asynchronous: true
                  onStatusChanged: if (status === Image.Error) source = "file://" + Quickshell.shellDir + "/assets/error.png"
                }
              }
              Text {
                anchors.top: tile.bottom
                anchors.topMargin: 7
                width: parent.width - 8
                x: 4
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                maximumLineCount: 1
                text: cell.modelData.name
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: 12
              }
              MouseArea {
                id: cellArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: mouse => {
                  if (mouse.button === Qt.RightButton) {
                    var pos = mapToItem(contextMenu.parent, mouse.x, mouse.y)
                    contextMenu.appName = cell.modelData.icon
                    contextMenu.x = Math.min(pos.x, panel.x + panel.width - contextMenu.width)
                    contextMenu.y = pos.y
                    contextMenu.visible = true
                  } else if (contextMenu.visible) contextMenu.visible = false
                  else root.launch(cell.modelData)
                }
              }
            }
          }

          Text {
            anchors.centerIn: parent
            visible: grid.count === 0
            text: searchInput.text !== "" ? "No matching apps" : "Nothing here yet"
            color: Theme.textMuted
            font.family: Theme.font
            font.pixelSize: 13
          }
        }
      }

      // Profil, setelan, daya
      RowLayout {
        Layout.fillWidth: true
        Layout.preferredHeight: 40
        spacing: 12

        ClippingRectangle {
          Layout.leftMargin: 4
          Layout.preferredWidth: 36
          Layout.preferredHeight: 36
          radius: 18
          color: Theme.card
          Image {
            anchors.fill: parent
            source: "file://" + Quickshell.shellDir + "/assets/profile.jpg"
            sourceSize: Qt.size(72, 72)
            fillMode: Image.PreserveAspectCrop
          }
        }

        Text {
          Layout.fillWidth: true
          text: Quickshell.env("USER") || ""
          color: Theme.text
          font.family: Theme.font
          font.pixelSize: 14
          font.weight: Font.DemiBold
          elide: Text.ElideRight
        }

        Repeater {
          model: ["settings", "power"]
          Rectangle {
            required property string modelData
            Layout.preferredWidth: 40
            Layout.preferredHeight: 40
            radius: 20
            color: footArea.containsMouse ? Theme.cardHover : Theme.card
            SvgIcon {
              anchors.centerIn: parent
              source: Icons.url(modelData)
              size: 18
              color: Theme.text
            }
            MouseArea {
              id: footArea
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onClicked: {
                root.requestClose()
                if (modelData === "power") root.requestPowerMenu()
                else Qt.callLater(() => { isShellSettingsVisible = true })
              }
            }
          }
        }
      }
    }
  }

  // Klik kanan: tambahkan ke dock
  Rectangle {
    id: contextMenu
    property string appName
    visible: false
    width: 150
    height: 40
    z: 99
    color: Theme.base
    radius: Theme.radiusItem
    border.color: Theme.line
    border.width: 1
    Rectangle {
      anchors.fill: parent
      anchors.margins: 4
      radius: 8
      color: ctxArea.containsMouse ? Theme.cardHover : "transparent"
    }
    Text {
      anchors.centerIn: parent
      text: "Add to dock"
      color: Theme.text
      font.family: Theme.font
      font.pixelSize: 13
    }
    MouseArea {
      id: ctxArea
      anchors.fill: parent
      hoverEnabled: true
      onClicked: {
        addProcess.command = ["python3", Quickshell.shellDir + "/scripts/app_manager.py", "add", contextMenu.appName]
        addProcess.running = true
        contextMenu.visible = false
      }
    }
  }

  Process {
    id: addProcess
    command: ["echo", ""]
    onExited: loadPinned.running = true
  }
}
