import QtQuick

// drawBtn(): chamfered (top-left / bottom-right cut) button with hover glow.
Item {
    id: b
    property string label: ""
    property string icon: ""          // nerd-font glyph, optional
    property bool active: false
    property bool pulse: false        // armed / confirm state
    property color col: Theme.cyan
    signal clicked()

    property bool hovered: ma.containsMouse
    readonly property color c: hovered ? Theme.hover : col
    readonly property real fillA: active ? (hovered ? 0.62 : 0.55) : (hovered ? 0.5 : 0.34)
    readonly property real strokeA: active ? (hovered ? 1 : 0.97) : (hovered ? 1 : 0.78)

    implicitWidth: 150; implicitHeight: 26

    Canvas {
        id: cv
        anchors.fill: parent
        onPaint: {
            const ctx = getContext("2d"); ctx.reset()
            const w = width, h = height, k = 6
            const path = () => { ctx.beginPath(); ctx.moveTo(k, 0); ctx.lineTo(w, 0); ctx.lineTo(w, h - k); ctx.lineTo(w - k, h); ctx.lineTo(0, h); ctx.lineTo(0, k); ctx.closePath() }
            path(); ctx.fillStyle = Theme.mul(b.c, 0.18, b.fillA); ctx.fill()
            if (b.hovered || b.pulse) { path(); ctx.strokeStyle = Theme.a(b.c, 0.45); ctx.lineWidth = 2.6; ctx.stroke() }
            path(); ctx.strokeStyle = Theme.a(b.c, b.strokeA); ctx.lineWidth = b.hovered ? 1.3 : 0.9; ctx.stroke()
        }
        Connections { target: b; function onHoveredChanged() { cv.requestPaint() } function onActiveChanged() { cv.requestPaint() } function onColChanged() { cv.requestPaint() } function onPulseChanged() { cv.requestPaint() } }
    }
    Row {
        anchors.centerIn: parent
        spacing: 6
        HudText { visible: b.icon !== ""; text: b.icon; iconFont: true; px: 12; col: b.c; alpha: b.hovered ? 1 : 0.95; anchors.verticalCenter: parent.verticalCenter }
        HudText { text: b.label; px: 11; font.bold: true; col: b.c; alpha: b.hovered ? 1 : 0.95; anchors.verticalCenter: parent.verticalCenter }
    }
    SequentialAnimation on opacity {
        running: b.pulse; loops: Animation.Infinite; alwaysRunToEnd: true
        NumberAnimation { to: 0.55; duration: 260 } NumberAnimation { to: 1; duration: 260 }
    }
    MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: b.clicked() }
}
