import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import "../services"
import "../components"
import ".."

// Tab Profile: siapa di kiri, perangkat di kanan
Item {
  id: root
  property var user: ({})
  property var laptop: ({})

  RowLayout {
    anchors.fill: parent
    spacing: 12

    // Pengguna
    Rectangle {
      Layout.preferredWidth: 200
      Layout.fillHeight: true
      radius: Theme.radiusCard
      color: Theme.card

      Column {
        anchors.horizontalCenter: parent.horizontalCenter
        y: (parent.height - facts.height - 8 - height) / 2
        spacing: 16

        Rectangle {
          anchors.horizontalCenter: parent.horizontalCenter
          width: 136; height: 136; radius: 68
          color: "transparent"
          border.width: 2
          border.color: Theme.accent
          ClippingRectangle {
            anchors.centerIn: parent
            width: 124; height: 124
            radius: 62
            color: Theme.card
            Image {
              anchors.fill: parent
              source: "file://" + Quickshell.shellDir + "/assets/profile.jpg"
              sourceSize: Qt.size(248, 248)
              fillMode: Image.PreserveAspectCrop
            }
          }
        }
        Text {
          anchors.horizontalCenter: parent.horizontalCenter
          width: Math.min(implicitWidth, 168)
          elide: Text.ElideRight
          text: root.user.username || ""
          color: Theme.text
          font.family: Theme.font
          font.pixelSize: 22
          font.weight: Font.DemiBold
        }
      }

      // Baris yang sama gayanya dan sejajar dengan tabel di kanan
      Column {
        id: facts
        x: 20
        width: parent.width - 40
        anchors { bottom: parent.bottom; bottomMargin: 8 }
        Repeater {
          model: [
            { k: "Session", v: root.user.wm },
            { k: "Uptime", v: root.user.uptime }
          ]
          Item {
            required property var modelData
            width: facts.width
            height: specs.rowHeight
            Rectangle { width: parent.width; height: 1; color: Theme.line }
            Text {
              id: factName
              anchors.verticalCenter: parent.verticalCenter
              text: modelData.k
              color: Theme.textMuted
              font.family: Theme.font
              font.pixelSize: 13
            }
            Text {
              anchors { left: factName.right; leftMargin: 10; right: parent.right; verticalCenter: parent.verticalCenter }
              horizontalAlignment: Text.AlignRight
              elide: Text.ElideRight
              text: modelData.v || "–"
              color: Theme.text
              font.family: Theme.font
              font.pixelSize: 13
              font.weight: Font.Medium
            }
          }
        }
      }
    }

    // Perangkat
    Rectangle {
      Layout.fillWidth: true
      Layout.fillHeight: true
      radius: Theme.radiusCard
      color: Theme.card

      ColumnLayout {
        id: specs
        readonly property int rowHeight: 38
        anchors.fill: parent
        anchors.leftMargin: 20
        anchors.rightMargin: 20
        anchors.topMargin: 16
        anchors.bottomMargin: 8
        spacing: 0

        Item {
          Layout.fillWidth: true
          Layout.fillHeight: true
        RowLayout {
          width: parent.width
          spacing: 14
          Image {
            id: logo
            visible: status === Image.Ready
            source: root.laptop.logo_path ? "file://" + root.laptop.logo_path : ""
            Layout.preferredWidth: 40
            Layout.preferredHeight: 40
            sourceSize: Qt.size(80, 80)
            fillMode: Image.PreserveAspectFit
          }
          Column {
            Layout.fillWidth: true
            Text {
              width: parent.width
              elide: Text.ElideRight
              text: root.laptop.model || "Loading..."
              color: Theme.text
              font.family: Theme.font
              font.pixelSize: 18
              font.weight: Font.DemiBold
            }
            Text {
              width: parent.width
              elide: Text.ElideRight
              text: [root.laptop.brand, root.laptop.distro].filter(x => x).join("  ·  ")
              color: Theme.textMuted
              font.family: Theme.font
              font.pixelSize: 13
            }
          }
        }
        }

        Repeater {
          model: [
            { k: "CPU", v: root.laptop.cpu },
            { k: "GPU", v: root.laptop.gpu },
            { k: "Memory", v: [root.laptop.ram, root.laptop.swap ? root.laptop.swap + " swap" : ""].filter(x => x).join("  ·  ") },
            { k: "Disk", v: root.laptop.disk },
            { k: "Display", v: root.laptop.display },
            { k: "Battery", v: root.laptop.battery },
            { k: "Kernel", v: root.laptop.kernel }
          ]
          Item {
            required property var modelData
            Layout.fillWidth: true
            Layout.preferredHeight: specs.rowHeight
            Rectangle { width: parent.width; height: 1; color: Theme.line }
            Text {
              anchors.verticalCenter: parent.verticalCenter
              text: modelData.k
              color: Theme.textMuted
              font.family: Theme.font
              font.pixelSize: 13
            }
            Text {
              x: 92
              width: parent.width - 92
              anchors.verticalCenter: parent.verticalCenter
              elide: Text.ElideRight
              text: modelData.v || "–"
              color: Theme.text
              font.family: Theme.font
              font.pixelSize: 13
              font.weight: Font.Medium
            }
          }
        }
      }
    }
  }
}
