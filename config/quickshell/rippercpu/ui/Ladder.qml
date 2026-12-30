import QtQuick

// ladder(): vertical segment gauge with breathing "extension" bars near the
// current level, a solid value chip, rail lines and XC/XT/BR/XY/CD ticks.
// Static parts (rails, ticks, icon, label) are rasterised once; the
// segments and chip are scene-graph rectangles so the 14 fps breathing
// costs only a few geometry updates per frame.
Item {
    id: l
    property real frac: 0            // smoothed 0..1
    property color col: Theme.amber
    property string icon: ""         // nerd glyph
    property string label: "CPU"
    property string valText: "0"
    property bool mirror: false      // extensions grow to the left (MEM side)
    property real t: 0               // animation clock (seconds)

    readonly property int colW: 30
    readonly property int reach: 190 // room for extensions + chip
    readonly property real cx: mirror ? width - 40 - colW : 40   // x of the 30px column
    readonly property real ty0: 30
    readonly property real track: height - 30 - 40
    readonly property int segH: 5
    readonly property int step: 10
    readonly property int segs: Math.max(1, Math.floor(track / step))
    readonly property real f: Math.max(0, Math.min(1, frac))
    readonly property int mi: Math.round((1 - f) * (segs - 1))
    readonly property real tt: t * 3.125
    readonly property var ext: [(58 + 92 * f) * (1 + 0.05 * Math.sin(tt)), (38 + 58 * f) * (1 + 0.07 * Math.sin(tt + 1.1)), (22 + 34 * f) * (1 + 0.09 * Math.sin(tt + 2.2))]

    implicitWidth: 40 + colW + reach

    // static: rails, ticks, icon, label
    Canvas {
        id: cv
        anchors.fill: parent
        onHeightChanged: requestPaint(); onWidthChanged: requestPaint()
        Connections { target: l; function onColChanged() { cv.requestPaint() } function onIconChanged() { cv.requestPaint() } }
        onPaint: {
            const ctx = getContext("2d"); ctx.reset()
            const x = l.cx, y = l.ty0, w = l.colW, track = l.track
            const DIM = Theme.dim, TICKS = ["XC", "XT", "BR", "XY", "CD"]
            ctx.strokeStyle = Theme.a(DIM, 0.22); ctx.lineWidth = 1
            for (const gx of [x - 16, x + w + 16]) { ctx.beginPath(); ctx.moveTo(gx + 0.5, y - 10); ctx.lineTo(gx + 0.5, y + track + 10); ctx.stroke() }
            ctx.font = "8px '" + Theme.mono + "'"; ctx.fillStyle = Theme.a(DIM, 0.4)
            TICKS.forEach((tk, i) => {
                const ty = y + 6 + (i / (TICKS.length - 1)) * (track - 16)
                ctx.textAlign = "right"; ctx.fillText(tk, x - 22, ty)
                ctx.textAlign = "left"; ctx.fillText(TICKS[(i + 2) % TICKS.length], x + w + 22, ty)
            })
            ctx.textAlign = "center"
            ctx.font = "13px '" + Theme.icon + "'"; ctx.fillStyle = Theme.a(l.col, 0.9); ctx.fillText(l.icon, x + w / 2, y - 20)
            ctx.font = "bold 9px '" + Theme.mono + "'"; ctx.fillStyle = Theme.a(l.col, 0.85); ctx.fillText(l.label, x + w / 2, y + track + 26)
        }
    }

    // segments
    Repeater {
        model: l.segs
        Rectangle {
            required property int index
            readonly property int k: l.mi - index
            readonly property real e: (k >= 0 && k < 3) ? l.ext[k] : 0
            readonly property bool marked: e > 0
            readonly property bool filled: index > l.mi
            x: l.mirror ? l.cx - e : l.cx
            y: l.ty0 + index * l.step
            width: l.colW + e; height: l.segH
            color: Theme.a((marked || filled) ? l.col : Theme.segOff, marked ? 0.98 : (filled ? 0.72 : 0.5))
        }
    }
    // value chip
    Rectangle {
        readonly property real e0: l.ext[0]
        x: l.mirror ? l.cx - e0 - 54 - 6 : l.cx + l.colW + e0 + 6
        y: l.ty0 + l.mi * l.step - 9
        width: 54; height: 22
        color: Theme.a(l.col, 0.95)
        HudText { anchors.centerIn: parent; text: l.valText; px: 15; font.bold: true; col: Theme.ink; alpha: 1 }
    }
}
