//@ pragma UseQApplication

import QtQuick
import Quickshell
import Quickshell.Services.Notifications

QtObject {
  id: root
  
  property list<Notification> notifications

  property var history: []
  property int lastUid: 0
  property var arrived: ({})   // id notifikasi -> waktu datang

  // Ikon aplikasi: dari notifikasinya, lalu dari daftar aplikasi terpasang
  function iconFor(n) {
    var icon = n.appIcon || ""
    if (/^(file|image|qrc):/.test(icon)) return icon
    if (icon.startsWith("/")) return "file://" + icon
    var names = [icon, n.desktopEntry || ""]
    var app = n.appName || ""
    if (app !== "" && app !== "notify-send") {
      var entry = DesktopEntries.heuristicLookup(n.desktopEntry || app)
      if (entry && entry.icon) names.push(entry.icon)
      names.push(app.toLowerCase())
    }
    for (var i = 0; i < names.length; i++) {
      if (names[i].startsWith("/")) return "file://" + names[i]
      var path = names[i] === "" ? "" : Quickshell.iconPath(names[i], true)
      if (path !== "") return path
    }
    return ""
  }

  function pictureFor(n) {
    var image = n.image || ""
    return image.startsWith("/") ? "file://" + image : image
  }

  // Semua yang perlu ditampilkan dari satu notifikasi yang masih hidup
  function present(n, now) {
    var hints = n.hints || {}
    var actions = [], canOpen = false
    for (var i = 0; n.actions && i < n.actions.length; i++) {
      if (n.actions[i].identifier === "default") canOpen = true
      else if (n.actions[i].text !== "" && actions.length < 3) actions.push(n.actions[i])
    }
    return {
      app: n.appName, title: n.summary, body: n.body, time: timeLabel(arrived[n.id] || now, now),
      icon: iconFor(n), image: pictureFor(n), glyph: n.appName === "Pomodoro" ? "clock" : "bell",
      person: /^(im|email|call)/.test(hints["category"] || ""),
      critical: n.urgency === NotificationUrgency.Critical,
      actions: actions, canOpen: canOpen
    }
  }

  // Sama, untuk yang sudah tersimpan di riwayat
  function describe(item, now) {
    return Object.assign({}, item, { app: item.appName, title: item.summary, time: timeLabel(item.timestamp, now) })
  }

  function dayName(stamp, now) {
    var days = Math.round((new Date(now).setHours(0, 0, 0, 0) - new Date(stamp).setHours(0, 0, 0, 0)) / 86400000)
    return days <= 0 ? "Today" : days === 1 ? "Yesterday" : "Earlier"
  }

  function timeLabel(stamp, now) {
    var minutes = Math.floor((now - stamp) / 60000)
    if (minutes < 1) return "now"
    if (minutes < 60) return minutes + "m"
    return Qt.formatDateTime(new Date(stamp), dayName(stamp, now) === "Earlier" ? "d MMM hh:mm" : "hh:mm")
  }

  function removeEntry(uid) {
    root.history = root.history.filter(item => item.uid !== uid)
  }

  // Tutup yang biasa, sisakan yang penting
  function clearNormal() {
    var gone = []
    for (var i = 0; i < root.notifications.length; i++)
      if (root.notifications[i].urgency !== NotificationUrgency.Critical) gone.push(root.notifications[i])
    gone.forEach(n => n.dismiss())
  }
  
  property NotificationServer server: NotificationServer {
    bodySupported: true
    bodyMarkupSupported: true
    actionsSupported: true
    imageSupported: true
    
    onNotification: (notification) => {
      console.log("=== NEW NOTIFICATION ===")
      console.log("App:", notification.appName)
      console.log("Summary:", notification.summary)
      console.log("Body:", notification.body)

      // Save to history
      root.arrived[notification.id] = Date.now()
      var shown = root.present(notification, Date.now())
      var entry = {
        uid: ++root.lastUid,
        icon: shown.icon,
        glyph: shown.glyph,
        person: shown.person,
        critical: shown.critical,
        // Gambar yang dikirim langsung oleh aplikasi hilang begitu notifikasinya ditutup
        image: shown.image.startsWith("file:") ? shown.image : "",
        appName: notification.appName,
        summary: notification.summary,
        body: notification.body,
        time: Qt.formatTime(new Date(), "hh:mm"),
        timestamp: Date.now()
      }
      var newHistory = root.history.slice()
      newHistory.unshift(entry)
      root.history = newHistory
      
      notification.tracked = true
      
      // CRITICAL FIX
      var temp = []
      for (var i = 0; i < root.notifications.length; i++) {
        temp.push(root.notifications[i])
      }
      temp.push(notification)
      root.notifications = temp
      
      console.log("Total notifications:", root.notifications.length)
      
      // HANDLE CLOSE
      notification.closed.connect(() => {
        console.log("Notification closed:", notification.summary)
        
        // CRITICAL FIX
        var newList = []
        for (var i = 0; i < root.notifications.length; i++) {
          if (root.notifications[i] !== notification) {
            newList.push(root.notifications[i])
          }
        }
        root.notifications = newList
        
        console.log("Remaining notifications:", root.notifications.length)
      })
    }
  }
  
  function dismiss(notification) {
    notification.dismiss()
  }

  function clearHistory() {
    root.history = []
  }
  
  function clearAll() {
    var notifsCopy = []
    for (var i = 0; i < root.notifications.length; i++) {
      notifsCopy.push(root.notifications[i])
    }
    root.notifications = []
    for (var i = 0; i < notifsCopy.length; i++) {
      notifsCopy[i].dismiss()
    }
  }

  function clearAllWithHistory() {
    clearHistory()
    clearAll()
  }
}
