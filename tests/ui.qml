import QtQuick
import QtTest
import Quickshell
import qs.Commons
import qs.Commons as Commons
import "plugin" as Plugin
import "plugin/BarModel.js" as Model

ShellRoot {
  id: harness
  property var prefs: Model.preferences({ favorites: ["bulk-rename", "color-picker"] })
  property int saves: 0
  Commons.Translations { id: translations; directory: Qt.resolvedUrl("plugin/i18n") }
  FloatingWindow {
    id: window
    implicitWidth: 420
    implicitHeight: 800
    color: Commons.Color.popups.background
    Rectangle {
      id: frame
      anchors.fill: parent
      color: Commons.Color.popups.background
      LayoutMirroring.enabled: Commons.I18n.rightToLeft
      LayoutMirroring.childrenInherit: true
    Flickable {
      id: viewport
      anchors.fill: parent
      anchors.margins: 16
      contentHeight: panel.implicitHeight
      clip: true
      Plugin.PluginSettings {
        id: panel
        width: parent.width
        preferences: harness.prefs
        strings: translations
        writable: true
        onSave: function(value) { harness.prefs = Model.preferences(value); harness.saves++ }
      }
    }
  }
  }
  TestCase {
    name: "PluginSettings"
    when: window.visible
    function test_controls() {
      wait(300)
      if (Quickshell.env("BAR_TEST_DARK") === "1") {
        Commons.Color.loadColors('background = "#1e1e2e"\nforeground = "#cdd6f4"\naccent = "#89b4fa"\n')
        Commons.Color.loadShell("")
        Commons.Color.loadUserShell("")
      }
      var defaultButton = findChild(panel, "defaultCategory")
      verify(defaultButton)
      mouseClick(defaultButton)
      compare(harness.prefs.defaultCategory, "files")
      mouseClick(findChild(panel, "rightClickAction"))
      compare(harness.prefs.rightClick, "popup")
      mouseClick(findChild(panel, "preset_0"))
      compare(harness.prefs.presets[0], 60)
      verify(harness.saves === 3)
      mouseClick(findChild(panel, "up_color-picker"))
      compare(harness.prefs.favorites[0], "color-picker")
      mouseClick(findChild(panel, "visibility_color-picker"))
      verify(harness.prefs.hidden.indexOf("color-picker") >= 0)
      verify(harness.prefs.favorites.indexOf("color-picker") < 0)
      mouseClick(findChild(panel, "visibility_color-picker"))
      verify(harness.prefs.hidden.indexOf("color-picker") < 0)
      var star = findChild(panel, "favorite_color-picker")
      star.forceActiveFocus()
      keyClick(Qt.Key_Space)
      compare(harness.prefs.favorites.length, 2)
      // A restored profile feeds the same live controls after a shell reload.
      var restored = JSON.parse(JSON.stringify(harness.prefs))
      harness.prefs = Model.preferences(restored)
      compare(harness.prefs.favorites[0], "bulk-rename")
      frame.grabToImage(function(result) { result.saveToFile(Quickshell.env("BAR_TEST_SHOT") || "/tmp/westfarthing-plugin-settings.png") })
      wait(400)
      console.log("UI_TEST_PASS")
      Qt.quit()
    }
  }
  Timer { interval: 10000; running: true; onTriggered: { console.error("UI_TEST_TIMEOUT"); Qt.quit() } }
}
