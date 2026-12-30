import QtQuick

// Text that decodes from scrambled glyphs with a red/cyan split. Call
// `play()` (or change `text`) to run a decode pass.
Item {
    id: g
    property string text: ""
    property string family: Cyber.mono
    property real px: 12
    property bool bold: true
    property color col: Cyber.cyan
    property real alpha: 1
    property int durationMs: 320
    property real p: 1

    readonly property real gg: 1 - Math.max(0, Math.min(1, p))
    readonly property string gly: "ABCDEF0123456789#%&/<>*=+|"
    function scramble(s, amt) {
        if (amt < 0.02) return s
        let o = ""
        for (const c of s) o += (c === " ") ? c : (Math.random() < amt * 0.55 ? gly[(Math.random() * gly.length) | 0] : c)
        return o
    }
    property string shown: text
    function play() { if (Cyber.animations) decode.restart(); else shown = text }
    onTextChanged: play()
    Timer { interval: 40; running: g.gg >= 0.02; repeat: true; onTriggered: g.shown = g.scramble(g.text, g.gg) }
    onGgChanged: if (gg < 0.02) shown = text
    NumberAnimation { id: decode; target: g; property: "p"; from: 0; to: 1; duration: g.durationMs }

    implicitWidth: main.implicitWidth; implicitHeight: main.implicitHeight
    readonly property real ox: 1.2 + gg * 2.4
    Text { visible: g.gg > 0.04; x: -g.ox; text: g.shown; font.family: g.family; font.pixelSize: g.px; font.bold: g.bold; color: Cyber.a(Cyber.red, g.alpha * 0.5); renderType: Text.NativeRendering }
    Text { visible: g.gg > 0.04; x: g.ox;  text: g.shown; font.family: g.family; font.pixelSize: g.px; font.bold: g.bold; color: Cyber.a(Cyber.cyan, g.alpha * 0.4); renderType: Text.NativeRendering }
    Text { id: main; text: g.shown; font.family: g.family; font.pixelSize: g.px; font.bold: g.bold; color: Cyber.a(g.col, g.alpha); renderType: Text.NativeRendering }
}
