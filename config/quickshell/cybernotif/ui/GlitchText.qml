import QtQuick

// glitchText(): text that decodes from scrambled glyphs as `p` goes 0→1,
// with a red/cyan split while decoding, plus optional glow.
Item {
    id: g
    property string text: ""
    property string family: NTheme.neue
    property real px: 14
    property bool bold: true
    property color col: NTheme.notiffg
    property real alpha: 1
    property real p: 1               // decode progress
    property real glow: 0
    property string align: "l"       // l | r | c  (anchor at x)
    property real clock: 0           // re-scramble driver

    readonly property real gg: 1 - Math.max(0, Math.min(1, p))
    readonly property string gly: "ABCDEF0123456789#%&/<>*=+|"
    function scramble(s, amt) {
        if (amt < 0.02) return s
        let o = ""
        for (const c of s) o += (c === " ") ? c : (Math.random() < amt * 0.55 ? gly[(Math.random() * gly.length) | 0] : c)
        return o
    }
    property string shown: text
    onClockChanged: if (gg >= 0.02) shown = scramble(text, gg)
    onTextChanged: shown = gg >= 0.02 ? scramble(text, gg) : text
    onGgChanged: if (gg < 0.02) shown = text

    width: main.width; height: main.height
    readonly property real ox: 1.4 + gg * 2.6
    transform: Translate { x: g.align === "r" ? -main.width : (g.align === "c" ? -main.width / 2 : 0) }
    visible: alpha > 0.01

    Text { visible: g.gg > 0.04; x: -g.ox; text: g.shown; font.family: g.family; font.pixelSize: g.px; font.bold: g.bold; color: Qt.rgba(1, 0.157, 0.235, g.alpha * 0.5) }
    Text { visible: g.gg > 0.04; x: g.ox;  text: g.shown; font.family: g.family; font.pixelSize: g.px; font.bold: g.bold; color: Qt.rgba(0.157, 0.9, 1, g.alpha * 0.4) }
    Text {
        id: main
        text: g.shown; font.family: g.family; font.pixelSize: g.px; font.bold: g.bold
        color: NTheme.a(g.col, g.alpha)
        style: g.glow > 0 ? Text.Outline : Text.Normal; styleColor: NTheme.a(g.col, g.glow * g.alpha * 0.45)
    }
}
