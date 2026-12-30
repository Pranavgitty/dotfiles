import QtQuick

// slotSq(): bevelled stat tile with label, big value and a vertical fill bar.
Item {
    id: s
    property string label: ""
    property string value: ""
    property real frac: -1          // <0 hides the bar
    property color col: Theme.cyan
    property bool hot: false
    readonly property color c: hot ? Theme.red : col

    implicitWidth: 120; implicitHeight: 62

    Canvas {
        id: cv
        anchors.fill: parent
        onPaint: {
            const ctx = getContext("2d"); ctx.reset()
            const w = width, h = height
            const bevel = (x, y, bw, bh, k) => { ctx.beginPath(); ctx.moveTo(x, y); ctx.lineTo(x + bw - k, y); ctx.lineTo(x + bw, y + k); ctx.lineTo(x + bw, y + bh); ctx.lineTo(x + k, y + bh); ctx.lineTo(x, y + bh - k); ctx.closePath() }
            bevel(0.5, 0.5, w - 1, h - 1, 10); ctx.fillStyle = Theme.mul(s.c, 0.16, 0.30); ctx.fill()
            bevel(0.5, 0.5, w - 1, h - 1, 10); ctx.strokeStyle = Theme.a(s.c, s.hot ? 0.95 : 0.6); ctx.lineWidth = 1.1; ctx.stroke()
            bevel(6, 6, w - 12, h - 12, 6); ctx.strokeStyle = Theme.a(s.c, 0.14); ctx.lineWidth = 0.8; ctx.stroke()
            if (s.frac >= 0) {
                const bh = h - 22, fh = bh * Math.max(0, Math.min(1, s.frac))
                ctx.fillStyle = Theme.a(s.c, 0.14); ctx.fillRect(w - 14, 11, 5, bh)
                ctx.fillStyle = Theme.a(s.c, 0.92); ctx.fillRect(w - 14, 11 + bh - fh, 5, fh)
            }
        }
        Connections { target: s; function onFracChanged() { cv.requestPaint() } function onHotChanged() { cv.requestPaint() } function onColChanged() { cv.requestPaint() } }
        onWidthChanged: requestPaint(); onHeightChanged: requestPaint()
    }
    HudText { x: 10; y: 6; text: s.label; mono: true; px: 9.5; font.bold: true; col: s.c; alpha: 0.95 }
    HudText { x: 10; y: s.width < 80 ? 26 : 23; text: s.value; px: s.width < 80 ? 13 : 17; font.bold: true; col: s.c; alpha: 0.97; width: parent.width - 22; elide: Text.ElideRight }
}
