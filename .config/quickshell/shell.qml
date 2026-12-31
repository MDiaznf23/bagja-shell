//@ pragma UseQApplication

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "./config"
import "./services"
import "./tooltips"
import "./popups"
import "./panels"
import "./screen"
import "./bars"

ShellRoot {
  property bool isDashboardVisible: false
  property bool isMenuVisible: false
  property bool isPanelVisible: false
  property bool isWallpaperPickerVisible: false
  property bool isAppLauncherVisible: false
  property bool isOSDPopupVisible: false
  property bool isNotificationPopupVisible: false
  property bool isBluetoothPanelVisible: false
  property bool isWifiPanelVisible: false
  property bool isAudioPanelVisible: false
  property bool isNotificationPanelVisible: false
  property bool isPowerMenuVisible: false
  property bool isClipboardPanelVisible: false
  property bool isShellSettingsVisible: false
  property bool isWorkspaceOverviewVisible: false
  property bool isSnapshotSessionVisible: false
  property bool isLocked: false
  property bool dndEnabled: false
  
  // Notification Server - Singleton instance
  NotificationServer {
    id: notificationServer
    
    property var notificationsMonitor: notificationServer.notifications
    onNotificationsMonitorChanged: {
      if (notificationServer.notifications.length > 0) {
        if (!isNotificationPopupVisible && !isNotificationPanelVisible && !dndEnabled) {
          isNotificationPopupVisible = true
        }
      } 
      else {
        if (isNotificationPopupVisible) {
          notificationPopup.shouldAnimate = false
          notifCloseTimer.start()
        }
      }
    }
  }

  IpcHandler {
    target: "snapshotsession"
    function toggle() {
        if (!Compositor.hasSessions) return
        if (isSnapshotSessionVisible) {
            snapshotSession.isShowing = false
            snapshotSessionCloseTimer.start()
        } else {
            closeAllPanels()
            closeSecondaryPanels()
            isSnapshotSessionVisible = true
        }
    }
  }

  IpcHandler {
    target: "workspaceoverview"
    function toggle() {
      if (isWorkspaceOverviewVisible) {
        workspaceOverview.isShowing = false
        workspaceOverviewCloseTimer.start()
      } else {
        closeAllPanels()
        closeSecondaryPanels()
        isWorkspaceOverviewVisible = true
      }
    }
  }

  IpcHandler {
    target: "lockscreen"

    function lock() {
        isLocked = true
    }

    function unlock() {
        isLocked = false
    }
  }
  
  IpcHandler {
    target: "wallpaper"
    
    function toggle() {
      if (isWallpaperPickerVisible) {
        wallpaperPickerWindow.isShowing = false
        wallpaperCloseTimer.start()
      } else {
        closeSecondaryPanels()
        isWallpaperPickerVisible = true
      }
    }
  }

  IpcHandler {
    target: "powermenu"
    function display() {
      if (isPowerMenuVisible) {
        powerMenu.isShowing = false
        powerMenuCloseTimer.start()
      } else {
        closeAllPanels()
        closeSecondaryPanels()
        isPowerMenuVisible = true
      }
    }
  }
  
  IpcHandler {
    target: "launcher"
    
    function toggle() {
      if (isAppLauncherVisible) {
        appLauncher.isShowing = false
        closeDelayTimer.start()
      } else {
        isAppLauncherVisible = true
      }
    }
    
    function show() {
      closeAllPanels()
      isAppLauncherVisible = true
    }
    
    function hide() {
      isAppLauncherVisible = false
    }
  }
  
  IpcHandler {
    target: "osd"

    function open() {
      if (!isOSDPopupVisible) {
        closeSecondaryPanels()
        isOSDPopupVisible = true
      } 
      else {
        osdPopup.isShowing = true
        osdPopup.restartTimer()
      }
    }
  }
  
  IpcHandler {
    target: "notifications"
    
    function clearAll() {
      notificationServer.clearAll()
    }
  }

  WlSessionLock {
    id: sessionLock
    locked: isLocked

    WlSessionLockSurface {
      LockScreen {
        anchors.fill: parent
        onUnlocked: isLocked = false
      }
    }
  }

  // Hanya satu panel dari top bar yang terbuka. Membuka yang satu menutup yang
  // lain; diklik lagi saat masih menutup, panelnya langsung terbuka kembali.
  function openOnly(panel, closeTimer, flag) {
    closeAllPanels()
    closeSecondaryPanels()
    closeTimer.stop()
    if (panel.visible) panel.isShowing = true
    else flag()
  }

  function closeSecondaryPanels() {
    if (isOSDPopupVisible) {
      osdPopup.isShowing = false
      osdCloseTimer.start()
    }
    if (isWallpaperPickerVisible) {
      wallpaperPickerWindow.isShowing = false
      wallpaperCloseTimer.start()
    } else {
      isWallpaperPickerVisible = false
    }

    if (isPanelVisible) {
      panelSettings.isShowing = false
      panelCloseTimer.start()
    } else {
      isPanelVisible = false
    }

    if (isWifiPanelVisible) {
      wifiPanel.isShowing = false
      wifiCloseTimer.start()
    } else {
      isWifiPanelVisible = false
    }

    if (isBluetoothPanelVisible) {
      bluetoothPanel.isShowing = false
      bluetoothCloseTimer.start()
    } else {
      isBluetoothPanelVisible = false
    }

    if (isAudioPanelVisible) {
      audioPanel.isShowing = false
      audioCloseTimer.start()
    } else {
      isAudioPanelVisible = false
    }

    if (isNotificationPanelVisible) {
      notificationPanel.isShowing = false
      notificationPanelCloseTimer.start()
    } else {
      isNotificationPanelVisible = false
    }

    if (isClipboardPanelVisible) {
      clipboardPanel.isShowing = false
      clipboardCloseTimer.start()
    } else {
      isClipboardPanelVisible = false
    }
  }

  function closeAllPanels() {
    if (isMenuVisible) {
      appMenu.isShowing = false
      menuCloseTimer.start()
    } else {
      isMenuVisible = false
    }

    if (isAppLauncherVisible) {
      appLauncher.isShowing = false
      closeDelayTimer.start()
    } else {
      isAppLauncherVisible = false
    }

    if (isDashboardVisible) {
      dashboard.isShowing = false
      dashboardCloseTimer.start()
    } else {
      isDashboardVisible = false
    }
  }

  Timer {
    id: workspaceOverviewCloseTimer
    interval: 330
    onTriggered: isWorkspaceOverviewVisible = false
  }

  WorkspaceOverview {
    id: workspaceOverview
    visible: isWorkspaceOverviewVisible
    onRequestClose: {
      workspaceOverview.isShowing = false
      workspaceOverviewCloseTimer.start()
    }
  }

  // Timer
  Timer {
      id: snapshotSessionCloseTimer
      interval: 330
      onTriggered: isSnapshotSessionVisible = false
  }

  // Instance
  SnapshotSession {
      id: snapshotSession
      visible: isSnapshotSessionVisible
      onRequestClose: {
          snapshotSession.isShowing = false
          snapshotSessionCloseTimer.start()
      }
  }

  Timer {
    id: notifCloseTimer
    interval: 330
    onTriggered: isNotificationPopupVisible = false
  }
  
  Variants {
    model: Quickshell.screens
    TopBar {
      id: topBar
      required property var modelData
      screen: modelData
      isOpen: isDashboardVisible
      isMenuOpen: isMenuVisible
      anyPanelOpen: isPanelVisible || isWifiPanelVisible || isBluetoothPanelVisible || isAudioPanelVisible || isNotificationPanelVisible || isClipboardPanelVisible
      onToggleClicked: {
        if (isDashboardVisible && dashboard.isShowing) {
          dashboard.isShowing = false
          dashboardCloseTimer.start()
        } else {
          openOnly(dashboard, dashboardCloseTimer, () => isDashboardVisible = true)
        }
      }
      onMenuClicked: {
        if (isMenuVisible && appMenu.isShowing) {
          appMenu.isShowing = false
          menuCloseTimer.start()
        } else {
          openOnly(appMenu, menuCloseTimer, () => isMenuVisible = true)
        }
      }

      onClipboardClicked: {
        if (isClipboardPanelVisible && clipboardPanel.isShowing) {
          clipboardPanel.isShowing = false
          clipboardCloseTimer.start()
        } else {
          openOnly(clipboardPanel, clipboardCloseTimer, () => isClipboardPanelVisible = true)
        }
      }
      onPanelClicked: {
        if (isPanelVisible && panelSettings.isShowing) {
          panelSettings.isShowing = false
          panelCloseTimer.start()
        } else {
          openOnly(panelSettings, panelCloseTimer, () => isPanelVisible = true)
        }
      }
      onNotificationClicked: {
        if (isNotificationPanelVisible && notificationPanel.isShowing) {
          notificationPanel.isShowing = false
          notificationPanelCloseTimer.start()
        } else {
          isNotificationPopupVisible = false
          openOnly(notificationPanel, notificationPanelCloseTimer, () => isNotificationPanelVisible = true)
        }
      }
    }
  
  }

  // Semua bar dibuat satu per monitor (Variants), supaya monitor kedua
  // tidak kosong. Panel pop-up (dashboard, launcher, dll) tetap satu.
  Variants {
    model: Quickshell.screens
    LeftBar {
      id: leftBar
      required property var modelData
      screen: modelData
      menuVisible: isMenuVisible
      launcherVisible: isAppLauncherVisible
    }
  }
  Variants {
    model: Quickshell.screens
    RightBar {
      required property var modelData
      screen: modelData
    }
  }
  Variants {
    model: Quickshell.screens
    BottomBar {
      id: bottomBar
      required property var modelData
      screen: modelData
    }
  }
  Variants {
    model: Quickshell.screens
    CornerConnector {
      required property var modelData
      targetScreen: modelData
    }
  }

  Timer {
    id: menuCloseTimer
    interval: 330
    onTriggered: isMenuVisible = false
  }

  Menu {
    id: appMenu
    visible: isMenuVisible
    onRequestClose: {
      appMenu.isShowing = false  
      menuCloseTimer.start()     
    }
    onRequestPowerMenu: {
      appMenu.isShowing = false
      menuCloseTimer.start()
      powerMenuOpenTimer.start()
    }
  }

  Timer {
    id: shellSettingsCloseTimer
    interval: 330
    onTriggered: isShellSettingsVisible = false
  }

  ShellSettings {
    id: shellSettings
    visible: isShellSettingsVisible
    onRequestClose: {
      shellSettings.isShowing = false
      shellSettingsCloseTimer.start()
    }
    onVisibleChanged: if (!visible) isShellSettingsVisible = false  
  }

  Timer {
    id: dashboardCloseTimer
    interval: 330
    onTriggered: isDashboardVisible = false
  }

  Dashboard {
    id: dashboard
    visible: isDashboardVisible
    onRequestClose: {
      dashboard.isShowing = false
      dashboardCloseTimer.start()
    }
  }

  Timer {
    id: panelCloseTimer
    interval: 330
    onTriggered: isPanelVisible = false
  }

  PanelSettings {
    id: panelSettings
    visible: isPanelVisible
    dndActive: dndEnabled 
    onDndToggled: dndEnabled = !dndEnabled
    onRequestClose: {
      panelSettings.isShowing = false
      panelCloseTimer.start()
    }
    onOpenWifi: {
      isPanelVisible = false
      isWifiPanelVisible = true
    }
    onOpenBluetooth: {
      isPanelVisible = false
      isBluetoothPanelVisible = true
    }
    onOpenAudio: {
      isPanelVisible = false
      isAudioPanelVisible = true
    }
  }

  Timer {
    id: notificationPanelCloseTimer
    interval: 330
    onTriggered: isNotificationPanelVisible = false
  }

  NotificationPanel {
    id: notificationPanel
    visible: isNotificationPanelVisible
    notifServer: notificationServer
    dndActive: dndEnabled
    onDndToggled: dndEnabled = !dndEnabled
    onRequestClose: {
      notificationPanel.isShowing = false
      notificationPanelCloseTimer.start()
    }
  }

  Timer {
    id: wallpaperCloseTimer
    interval: 330
    onTriggered: isWallpaperPickerVisible = false
  }

  WallpaperPicker {
    id: wallpaperPickerWindow
    visible: isWallpaperPickerVisible
    onRequestClose: {
      wallpaperPickerWindow.isShowing = false
      wallpaperCloseTimer.start()
    }
    onVisibleChanged: if (!visible) isWallpaperPickerVisible = false
  }

  Timer {
    id: clipboardCloseTimer
    interval: 330
    onTriggered: isClipboardPanelVisible = false
  }

  ClipboardPanel {
    id: clipboardPanel
    visible: isClipboardPanelVisible
    onRequestClose: {
      clipboardPanel.isShowing = false
      clipboardCloseTimer.start()
    }
  } 

  Timer {
    id: closeDelayTimer
    interval: 330
    onTriggered: isAppLauncherVisible = false
  }
  
  AppLauncher {
    id: appLauncher
    visible: isAppLauncherVisible
    onRequestClose: {
      isShowing = false
      closeDelayTimer.start()
    }
    onVisibleChanged: if (!visible) isAppLauncherVisible = false
  }

  function startCloseTimer() {
    closeDelayTimer.start()
  }

  Timer {
    id: osdCloseTimer
    interval: 330
    onTriggered: isOSDPopupVisible = false
  }

  OSDPopup {
    id: osdPopup
    visible: isOSDPopupVisible
    onRequestClose: isOSDPopupVisible = false
    onVisibleChanged: if (!visible) isOSDPopupVisible = false
  }
  
  NotificationPopup {
    id: notificationPopup
    notificationServer: notificationServer
    blockingPanelOpen: isNotificationPanelVisible
    shiftDownPanelOpen: isDashboardVisible || isPanelVisible || isBluetoothPanelVisible || isWifiPanelVisible || isAudioPanelVisible || isClipboardPanelVisible || isWallpaperPickerVisible
    osdOpen: isOSDPopupVisible
    dndActive: dndEnabled
  }

  Timer {
    id: bluetoothCloseTimer
    interval: 330
    onTriggered: isBluetoothPanelVisible = false
  }

  BluetoothPanel {
    id: bluetoothPanel
    visible: isBluetoothPanelVisible
    onRequestClose: {
      bluetoothPanel.isShowing = false
      bluetoothCloseTimer.start()
    }
  }

  Timer {
    id: wifiCloseTimer
    interval: 330
    onTriggered: isWifiPanelVisible = false
  }

  WifiPanel {
    id: wifiPanel
    visible: isWifiPanelVisible
    onRequestClose: {
      wifiPanel.isShowing = false
      wifiCloseTimer.start()
    }
  }

  Timer {
    id: audioCloseTimer
    interval: 330
    onTriggered: isAudioPanelVisible = false
  }

  AudioPanel {
    id: audioPanel
    visible: isAudioPanelVisible
    onRequestClose: {
      audioPanel.isShowing = false
      audioCloseTimer.start()
    }
  }

  Timer {
    id: powerMenuCloseTimer
    interval: 330
    onTriggered: isPowerMenuVisible = false
  }

  Timer {
    id: powerMenuOpenTimer
    interval: 340
    onTriggered: isPowerMenuVisible = true
  }

  // Instance
  PowerMenu {
    id: powerMenu
    visible: isPowerMenuVisible
    onRequestClose: {
      powerMenu.isShowing = false
      powerMenuCloseTimer.start()
    }
  }
}
