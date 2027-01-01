import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons as Commons

ShellRoot {
  id: root
  property var view
  property var splash
  property var wallpaper
  property int step: 0

  Item { id: host; width: 1000; height: 700 }

  function findItem(item, name, key = "objectName") {
    if (item[key] === name) return item
    for (var i = 0; i < item.children.length; i++) {
      var found = findItem(item.children[i], name, key)
      if (found) return found
    }
    return null
  }

  function check(condition, message) {
    if (!condition) throw new Error(message)
  }

  Process {
    id: installPicture
    command: ["install", "-D", Quickshell.env("OMARCHY_PATH") + "/icon.png", Commons.Color.currentThemePath + "/splash/unlock.png"]
  }

  Timer {
    interval: 150
    repeat: true
    running: true
    onTriggered: {
      try {
        if (root.step === 0) {
          var component = Qt.createComponent("file://" + Quickshell.env("OMARCHY_PATH") + "/shell/plugins/lock/LockView.qml")
          check(component.status === Component.Ready, component.errorString())
          root.view = component.createObject(host, {width: 1000, height: 700, backgroundPath: "/still.png", loadBackground: false})
          check(root.view !== null, component.errorString())
          root.wallpaper = findItem(root.view, "lockWallpaper")
          check(root.wallpaper.path === "", "hidden still must not decode")
          root.view.loadBackground = true
        } else if (root.step === 1) {
          check(root.wallpaper.path === "/still.png", "a still wallpaper shows itself")
          root.view.backgroundPath = "/video.mp4"
          root.view.videoPosterPath = "/poster.jpg"
        } else if (root.step === 2) {
          check(root.wallpaper.path === "/poster.jpg", "a video wallpaper shows its poster")
          root.view.loadBackground = false
        } else if (root.step === 3) {
          check(root.wallpaper.path === "", "unlock releases the poster image")
          root.view.config = {layout: "splash"}
          root.view.loadBackground = true
          var mark = findItem(root.view, "lockMark")
          var field = findItem(root.view, "lockField")
          root.view.width = 640
          root.view.height = 360
          check(mark.scale > 0, "the splash stays visible on a short output")
          check(mark.mapToItem(root.view, 0, mark.item.markBottom).y < field.y, "the splash clears the password field on a short output")
          root.view.width = 1000
          root.view.height = 700
          root.splash = mark.item
        } else if (root.step === 4) {
          if (root.splash.loading) return
          check(!root.splash.hasPicture, "the first theme shows the fallback logo")
          installPicture.running = true
        } else if (root.step === 5) {
          if (installPicture.running) return
          Commons.Color.loadShell("")
        } else if (root.step === 6) {
          if (root.splash.loading) return
          check(root.splash.hasPicture, "the new theme's picture replaces the logo while splash stays open")
          // A mark on a square picture at (200, 180) must stay there as
          // the lock crops the top and bottom, then the sides instead.
          root.view.backgroundPath = Quickshell.env("OMARCHY_PATH") + "/icon.png"
          root.view.config = {layout: "theme", wallpaper: {
            size: [300, 300], widgets: {"icon.png": [{id: "clock", offset: [50, 30], format: "HH:mm:ss"}]}
          }}
        } else if (root.step === 7 || root.step === 8) {
          if (!root.wallpaper.ready) return
          var time = root.view.now.toLocaleTimeString(Qt.locale(Commons.I18n.formatLocale), "HH:mm:ss")
          var label = findItem(root.view, time, "text")
          check(label && label.visible, "the clock on the picture shows the current time")
          var center = label.mapToItem(root.view, label.width / 2, label.height / 2)
          var expected = root.step === 7 ? Qt.point(666.67, 450) : Qt.point(316.67, 420)
          check(Math.abs(center.x - expected.x) < 3 && Math.abs(center.y - expected.y) < 3, "the clock follows the crop")
          root.view.width = 400
          root.view.now = new Date(root.view.now.getTime() + 60000)
        } else {
          console.log("LOCK_POSTER_TEST_PASS")
          Qt.quit()
        }
        root.step++
      } catch (error) {
        console.error("LOCK_POSTER_TEST_FAIL: " + error)
        Qt.quit()
      }
    }
  }
}
