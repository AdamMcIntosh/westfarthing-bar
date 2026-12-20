import QtQuick
import QtTest
import Quickshell
import qs.Commons
import qs.Commons as Commons
import "plugin" as Plugin

ShellRoot {
  id: harness
  property var saved: ({ unrelated: "keep-me" })
  property bool rejectSave: false
  property var widget: null
  QtObject {
    id: api
    function updateEntryInline(id, settings) {
      if (harness.rejectSave) throw new Error("fixture error")
      harness.saved = JSON.parse(JSON.stringify(settings))
    }
  }
  QtObject {
    id: bar
    property QtObject shell: api
    property bool vertical: false
    property int barSize: 30
    property string position: "top"
    property string fontFamily: Style.font.family
    property color barForeground: Commons.Color.foreground
    property color urgent: Commons.Color.urgent
    property bool foregroundAnimationEnabled: false
    property var activePopout: null
    function requestPopout(owner) { activePopout = owner }
    function releasePopout(owner) { activePopout = null }
    function hideTooltip(owner) {}
    function showTooltip(owner, text) {}
  }
  FloatingWindow {
    id: window
    implicitWidth: 450
    implicitHeight: 50
    Item { id: host; anchors.fill: parent }
  }
  TestCase {
    name: "PluginPersistence"
    when: window.visible
    function check(value, message) {
      if (!value) console.error("UI_TEST_FAILED " + (message || "assertion"))
      verify(value, message || "assertion")
    }
    function equal(actual, expected, message) {
      if (actual !== expected) console.error("UI_TEST_FAILED " + actual + " != " + expected + " " + (message || ""))
      compare(actual, expected, message || "comparison")
    }
    function test_controls() {
      var component = Qt.createComponent("plugin/BarWidget.qml")
      equal(component.status, Component.Ready, component.errorString())
      harness.widget = component.createObject(host, { bar: bar, settings: harness.saved })
      check(harness.widget)
      var widget = harness.widget
      widget.savePreferences({ favorites: ["bulk-rename", "color-picker"], defaultCategory: "files", rightClick: "none", presets: [15, 60, 120] })
      equal(harness.saved.unrelated, "keep-me")
      equal(harness.saved.preferences.favorites.length, 2)
      widget.rightClick()
      check(!widget.owlRequested && !widget.popupOpen)
      harness.rejectSave = true
      widget.setPreference("defaultCategory", "input")
      check(widget.settingsError.length > 0)
      equal(harness.saved.preferences.defaultCategory, "files")
      harness.rejectSave = false
      widget.destroy()
      wait(50)
      harness.widget = component.createObject(host, { bar: bar, settings: harness.saved })
      widget = harness.widget
      equal(widget.preferences.defaultCategory, "files")
      equal(widget.preferences.favorites[0], "bulk-rename")
      var popup = findChild(widget, "pluginPopup")
      check(popup)
      popup.triggerMode = "hover"
      widget.popupOpen = true
      wait(300)
      equal(widget.selectedCategory, "files")
      var scroll = findChild(widget, "popupContent")
      check(scroll.height > 0)
      check(scroll.height <= popup.contentHeight)
      scroll.parent.parent.grabToImage(function(result) { result.saveToFile("/tmp/westfarthing-plugin-popup.png") })
      wait(300)
      widget.settingsOpen = true
      wait(100)
      equal(scroll.contentY, 0)
      widget.close()
      check(!widget.settingsOpen)
      widget.destroy()
      console.log("UI_TEST_PASS")
      Qt.quit()
    }
  }
  Timer { interval: 10000; running: true; onTriggered: { console.error("UI_TEST_TIMEOUT"); Qt.quit() } }
}
