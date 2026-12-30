import QtQuick

// CyberArch corner-cluster button: chamfered square with a nerd glyph,
// optional value label to the right, `on` state tint, glitch on click.
Item {
    id: b
    property string icon: ""
    property string label: ""
    property bool on: true
    property color col: Cyber.cyan
    property color offCol: Cyber.dim
    property bool square: label === ""
    property int maxWidth: 0            // 0 = unbounded; else label elides
    property bool frame: true           // false = text only, same padding
    signal clicked()
    signal rightClicked()
    signal wheel(int delta)
    property bool hovered: ma.containsMouse
    readonly property color c: hovered ? Cyber.hover : (on ? col : offCol)

    implicitHeight: 26
    implicitWidth: square ? 26 : (maxWidth > 0 ? Math.min(row.implicitWidth + 20, maxWidth) : row.implicitWidth + 20)

    CutFrame {
        visible: b.frame
        anchors.fill: parent; k: 6
        fill: Cyber.mul(b.c, 0.2, b.on ? (b.hovered ? 0.6 : 0.42) : 0.18)
        stroke: Cyber.a(b.c, b.on || b.hovered ? 0.95 : 0.5)
        strokeWidth: b.hovered ? 1.3 : 0.9
        glowWidth: b.hovered ? 3 : 0
    }
    Row {
        id: row; anchors.centerIn: parent; spacing: 6
        HudText { text: b.icon; iconFont: true; px: 14; col: b.c; anchors.verticalCenter: parent.verticalCenter }
        HudText { id: lbl; visible: b.label !== ""; text: b.label; px: 11; font.bold: true; col: b.c; anchors.verticalCenter: parent.verticalCenter; elide: Text.ElideRight; width: b.maxWidth > 0 ? Math.min(implicitWidth, b.maxWidth - 20 - 6 - 16) : implicitWidth }
    }
    Glitch { id: gl; col: b.c }
    MouseArea {
        id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: e => { gl.fire(); if (e.button === Qt.RightButton) b.rightClicked(); else b.clicked() }
        onWheel: e => b.wheel(e.angleDelta.y > 0 ? 1 : -1)
    }
}
