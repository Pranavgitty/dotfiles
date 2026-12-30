import QtQuick

// procRow(): chamfered row with name / CPU / MEM columns. Selected rows glow
// red-pink; the pinned (selected) copy shows a pin glyph and extra details.
Item {
    id: r
    property var proc: ({})
    property bool selected: false
    property bool pinned: false
    property bool focused: false          // keyboard cursor
    property real cpuHX: width - 92       // right edge of CPU column
    property real memHX: width - 26
    signal clicked()
    signal rightClicked()

    height: 32
    readonly property color base: selected ? Theme.selRow : Theme.cyan
    readonly property color lbl: selected ? Theme.selRow : Theme.cyan
    readonly property color acc: selected ? Theme.selRow : Theme.acc

    Canvas {
        id: cv
        anchors.fill: parent
        onPaint: {
            const ctx = getContext("2d"); ctx.reset()
            const w = width, h = height, k = 5
            ctx.beginPath(); ctx.moveTo(k, 0.5); ctx.lineTo(w - 0.5, 0.5); ctx.lineTo(w - 0.5, h - k); ctx.lineTo(w - k, h - 0.5); ctx.lineTo(0.5, h - 0.5); ctx.lineTo(0.5, k); ctx.closePath()
            const on = r.selected, c = r.base
            ctx.fillStyle = on ? Qt.rgba(c.r * 0.2, c.g * 0.2, c.b * 0.24, 0.55) : Qt.rgba(c.r * 0.16, c.g * 0.16, c.b * 0.22, ma.containsMouse || r.focused ? 0.45 : 0.3)
            ctx.fill()
            ctx.strokeStyle = Theme.a(c, on ? 0.97 : (ma.containsMouse || r.focused ? 0.8 : 0.5)); ctx.lineWidth = on ? 1.2 : 0.9; ctx.stroke()
        }
        Connections { target: r; function onSelectedChanged() { cv.requestPaint() } function onFocusedChanged() { cv.requestPaint() } }
        Connections { target: ma; function onContainsMouseChanged() { cv.requestPaint() } }
        onWidthChanged: requestPaint()
    }
    HudText { visible: r.pinned; x: 10; anchors.verticalCenter: parent.verticalCenter; text: ""; iconFont: true; px: 10; col: r.base; alpha: 0.95 }
    HudText {
        x: r.pinned ? 28 : 12; anchors.verticalCenter: parent.verticalCenter
        text: (r.proc && r.proc.name) ? r.proc.name : ""
        px: 12; font.bold: true; col: r.lbl; alpha: 0.95
        width: Math.min(r.pinned ? 150 : 180, r.cpuHX - x - 70); elide: Text.ElideRight
    }
    // pinned row: pid / user / state / threads, in the gap before the CPU column
    HudText {
        visible: r.pinned; anchors.verticalCenter: parent.verticalCenter
        x: r.pinned ? 190 : 0; width: Math.max(0, r.cpuHX - 80 - x)
        text: r.proc ? ("PID " + r.proc.pid + "   " + (r.proc.user || "") + "   " + (r.proc.state || "") + "   THR " + (r.proc.threads || 0)) : ""
        mono: true; px: 9; col: r.base; alpha: 0.7; elide: Text.ElideRight
    }
    HudText { anchors.verticalCenter: parent.verticalCenter; x: r.cpuHX - width; text: (r.proc ? r.proc.cpu : 0) + "%"; mono: true; px: 10; col: r.acc; alpha: 0.92 }
    HudText { anchors.verticalCenter: parent.verticalCenter; x: r.memHX - width; text: (r.proc ? r.proc.mem : 0) + "%"; mono: true; px: 10; col: r.lbl; alpha: 0.85 }
    MouseArea {
        id: ma; anchors.fill: parent; hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => { if (mouse.button === Qt.RightButton) r.rightClicked(); else r.clicked() }
    }
}
