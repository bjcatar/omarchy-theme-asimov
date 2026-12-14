import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons

// Asimov caption: "Passage name · Book" in a bottom corner of the desktop.
// Reads the live background link and the installed theme's manifest.json, so it
// follows asimov-bg, "omarchy theme bg next" and the picker alike, and shows
// nothing when the wallpaper is not an Asimov passage. No text is drawn into the images.
Scope {
  id: root

  // Tuning knobs.
  readonly property bool atRight: false
  readonly property int edgeMargin: 28
  readonly property real labelOpacity: 0.62
  readonly property int fadeMs: 900

  property string passage: ""
  property string book: ""

  function apply(line) {
    var parts = String(line).split("\t")
    var next = parts.length >= 3 ? parts[1] : ""
    var nextBook = parts.length >= 3 ? parts[2] : ""
    if (next === passage && nextBook === book) return
    passage = next
    book = nextBook
    fade.restart()
  }

  Process {
    running: true
    command: ["bash", String(Qt.resolvedUrl("watch.sh")).replace("file://", "")]
    stdout: SplitParser {
      onRead: function(line) { root.apply(line) }
    }
  }

  property real shown: 0
  SequentialAnimation {
    id: fade
    NumberAnimation { target: root; property: "shown"; to: 0; duration: root.passage === "" ? root.fadeMs : root.fadeMs / 3 }
    NumberAnimation { target: root; property: "shown"; to: root.passage === "" ? 0 : 1; duration: root.fadeMs }
  }

  Variants {
    model: Quickshell.screens

    PanelWindow {
      required property var modelData
      screen: modelData

      anchors {
        left: !root.atRight
        right: root.atRight
        bottom: true
      }
      margins {
        left: root.edgeMargin
        right: root.edgeMargin
        bottom: root.edgeMargin - 6
      }

      implicitWidth: label.implicitWidth
      implicitHeight: label.implicitHeight
      color: "transparent"

      // Bottom layer: above the wallpaper, below every window and the bar.
      WlrLayershell.layer: WlrLayer.Bottom
      WlrLayershell.namespace: "asimov-caption"
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
      exclusionMode: ExclusionMode.Ignore
      // An empty input region: clicks go to whatever is underneath.
      mask: Region {}

      Row {
        id: label
        opacity: root.shown * root.labelOpacity
        spacing: 0

        Text {
          textFormat: Text.PlainText
          text: root.passage
          color: Commons.Color.foreground
          font.family: Commons.Style.fontFamily
          font.pixelSize: Math.round(Commons.Style.fontBaseSize * 1.1)
          style: Text.Raised
          styleColor: Qt.rgba(0, 0, 0, 0.45)
        }
        Text {
          textFormat: Text.PlainText
          text: root.passage === "" ? "" : "  \u00b7  " + root.book
          color: Commons.Color.muted
          font.family: Commons.Style.fontFamily
          font.pixelSize: Math.round(Commons.Style.fontBaseSize * 1.1)
          style: Text.Raised
          styleColor: Qt.rgba(0, 0, 0, 0.45)
        }
      }
    }
  }
}
