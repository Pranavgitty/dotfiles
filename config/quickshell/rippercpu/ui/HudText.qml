import QtQuick

// txt() from glass.ts: font face, px size, colour, alpha, bold, optional glow.
Text {
    id: t
    property real px: 11
    property real alpha: 1
    property color col: Theme.cyan
    property bool mono: false
    property bool iconFont: false
    property real glow: 0

    font.family: iconFont ? Theme.icon : (mono ? Theme.mono : Theme.title)
    font.pixelSize: px
    font.bold: false
    color: Theme.a(col, alpha)
    renderType: Text.NativeRendering
    style: glow > 0 ? Text.Outline : Text.Normal
    styleColor: Theme.a(col, glow * alpha * 0.5)
}
