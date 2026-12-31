import QtQuick
import QtQuick.Controls 
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../services"
import "../components"
import ".."

PanelWindow {
  id: osdPopup
  
  anchors {
    bottom: true
    right: true
  }
  
  margins {
    bottom: Theme.sideWidth - 1
    right: Theme.sideWidth - 1
  }
    
  implicitWidth: 116 + Theme.ear
  implicitHeight: 264 + Theme.ear
    
  color: "transparent"
  
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  
  exclusionMode: ExclusionMode.Ignore
  property bool isShowing: false
  
  signal requestClose()  
    
  Timer {
    id: hideTimer
    interval: 3000
    onTriggered: {
      isShowing = false
      closeDelayTimer.start()
    }  
  }

  Timer {
    id: closeDelayTimer
    interval: Theme.durPanel
    onTriggered: requestClose()
  }
    
  Process {
    id: getVolumeProc
    command: ["bash", "-c", "wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{printf \"%.0f\", $2 * 100}'"]
    running: false
    
    stdout: StdioCollector {
      onStreamFinished: {
        let vol = parseInt(this.text.trim())
        if (!isNaN(vol)) {
            volumeSlider.value = vol
        }
      }
    }
  }
    
  Process {
    id: getBrightnessProc
    command: ["bash", "-c", "brightnessctl -c backlight get | awk -v m=$(brightnessctl -c backlight max) 'm > 0 {printf \"%.0f\", 100 * ($1 / m) ^ 0.25}'"]
    running: false
    
    stdout: StdioCollector {
      onStreamFinished: {
        let bright = parseInt(this.text.trim())
        if (!isNaN(bright)) {
          brightnessSlider.value = bright
        }
      }
    }
  }
    
  AttachedPanel {
    side: "bottomRight"
    open: osdPopup.isShowing
    x: Theme.ear
    y: Theme.ear
    width: 116
    height: 264
    originX: screenW - Theme.sideWidth + 1 - width
    originY: screenH - Theme.sideWidth + 1 - height
    screenW: osdPopup.screen ? osdPopup.screen.width : 1920
    screenH: osdPopup.screen ? osdPopup.screen.height : 1080

    RowLayout {
      anchors.fill: parent
      anchors.rightMargin: 0
      anchors.topMargin: 12
      anchors.bottomMargin: 12 
      anchors.leftMargin: 12
      spacing: 0
      
      // --- VOLUME SLIDER ---
      ColumnLayout {
        Layout.fillHeight: true
        Layout.fillWidth: true
        spacing: 10
        
        Rectangle {
          Layout.alignment: Qt.AlignHCenter
          width: 36
          height: 36
          color: "transparent"

          SvgIcon {
            anchors.centerIn: parent
            source: Icons.volume(volumeSlider.value, false)
            size: 18
            color: Theme.accent
          }
        }
          
        Slider {
          id: volumeSlider
          Layout.fillHeight: true
          Layout.preferredWidth: 40
          Layout.alignment: Qt.AlignHCenter
          orientation: Qt.Vertical
              
          from: 0
          to: 100
          value: 50
          
          onMoved: {
            let vol = value / 100.0
            setVolumeProcess.command = ["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", vol.toFixed(2)]
            setVolumeProcess.running = true
            hideTimer.restart()
          }
                  
          background: Rectangle {
            x: volumeSlider.leftPadding + volumeSlider.availableWidth / 2 - width / 2
            y: volumeSlider.topPadding
            width: 4
            height: volumeSlider.availableHeight
            radius: 2
            color: Colors.osd_slider_track_bg
            
            Rectangle {
              y: parent.height * (1 - volumeSlider.position)
              width: parent.width
              height: parent.height * volumeSlider.position
              color: Colors.osd_slider_track_fill
              radius: 2
            }
          }
                  
          handle: Rectangle {
            x: volumeSlider.leftPadding + volumeSlider.availableWidth / 2 - width / 2
            y: volumeSlider.topPadding + volumeSlider.availableHeight * (1 - volumeSlider.position) - height / 2
            width: 16
            height: 16
            radius: 8
            color: Colors.osd_slider_handle
            border.color: "transparent"
            border.width: 1
          }
        }
              
        Text {
          font.family: Theme.font
          text: Math.round(volumeSlider.value) + "%"
          font.pixelSize: 12
          font.bold: true
          color: Colors.osd_value_text
          Layout.alignment: Qt.AlignHCenter
        }
      }

      ColumnLayout {
        Layout.fillHeight: true
        Layout.fillWidth: true
        spacing: 10
              
        Rectangle {
          Layout.alignment: Qt.AlignHCenter
          width: 36
          height: 36
          color: "transparent"

          SvgIcon {
            anchors.centerIn: parent
            source: Icons.url("sun")
            size: 18
            color: Theme.accent
          }
        }
              
        Slider {
          id: brightnessSlider
          Layout.fillHeight: true
          Layout.preferredWidth: 40
          Layout.alignment: Qt.AlignHCenter
          orientation: Qt.Vertical
              
          from: 0
          to: 100
          value: 50
            
          onMoved: {
            setBrightnessProcess.command = ["brightnessctl", "-c", "backlight", "-e4", "-n2", "s", Math.round(value) + "%"]
            setBrightnessProcess.running = true
            hideTimer.restart()
          }
                  
          background: Rectangle {
            x: brightnessSlider.leftPadding + brightnessSlider.availableWidth / 2 - width / 2
            y: brightnessSlider.topPadding
            width: 4
            height: brightnessSlider.availableHeight
            radius: 2
            color: Colors.osd_brightness_slider_track_bg
            
            Rectangle {
              y: parent.height * (1 - brightnessSlider.position)
              width: parent.width
              height: parent.height * brightnessSlider.position
              color: Colors.osd_brightness_slider_track_fill
              radius: 2
            }
          }
                  
          handle: Rectangle {
            x: brightnessSlider.leftPadding + brightnessSlider.availableWidth / 2 - width / 2
            y: brightnessSlider.topPadding + brightnessSlider.availableHeight * (1 - brightnessSlider.position) - height / 2
            width: 16
            height: 16
            radius: 8
            color: Colors.osd_brightness_slider_handle
            border.color: "transparent"
            border.width: 1
          }
        }
              
        Text {
          font.family: Theme.font
          text: Math.round(brightnessSlider.value) + "%"
          font.pixelSize: 12
          font.bold: true
          color: Colors.osd_brightness_value_text 
          Layout.alignment: Qt.AlignHCenter
        }
      }
    }
  }
    
  Process {
    id: setVolumeProcess
    running: false
  }
    
  Process {
    id: setBrightnessProcess
    running: false
  }

  function restartTimer() {
    hideTimer.restart()
    getVolumeProc.running = true
    getBrightnessProc.running = true
  }
  
  onVisibleChanged: {
    if (visible) {
      isShowing = true
      getVolumeProc.running = true
      getBrightnessProc.running = true
      hideTimer.restart()
    }
  }
} 
