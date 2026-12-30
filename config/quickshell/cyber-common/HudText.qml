import QtQuick

// Text with palette colour, alpha and optional outline glow.
Text {
    property real px: 11
    property real alpha: 1
    property color col: Cyber.cyan
    property bool mono: false
    property bool body: false
    property bool iconFont: false
    property real glow: 0

    font.family: iconFont ? Cyber.icon : (mono ? Cyber.mono : (body ? Cyber.body : Cyber.title))
    font.pixelSize: px
    color: Cyber.a(col, alpha)
    renderType: Text.NativeRendering
    style: glow > 0 ? Text.Outline : Text.Normal
    styleColor: Cyber.a(col, glow * alpha * 0.5)
}
