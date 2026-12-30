import QtQuick

// drawGraph(): filled line graph with a faint mid-line.
Canvas {
    id: g
    property var data: []
    property real maxV: 1
    property color col: Theme.cyan
    onDataChanged: requestPaint()
    onWidthChanged: requestPaint(); onHeightChanged: requestPaint()
    onPaint: {
        const ctx = getContext("2d"); ctx.reset()
        const w = width, h = height
        ctx.fillStyle = Theme.a(col, 0.06); ctx.fillRect(0, 0, w, h)
        ctx.strokeStyle = Theme.a(col, 0.22); ctx.lineWidth = 0.8; ctx.strokeRect(0.5, 0.5, w - 1, h - 1)
        ctx.strokeStyle = Theme.a(col, 0.1); ctx.lineWidth = 0.5
        ctx.beginPath(); ctx.moveTo(0, h / 2); ctx.lineTo(w, h / 2); ctx.stroke()
        const d = data
        if (!d || d.length < 2) return
        const n = d.length, step = w / (n - 1), mv = Math.max(1, maxV)
        const yOf = v => h - Math.min(1, Math.max(0, v / mv)) * (h - 2) - 1
        ctx.beginPath(); ctx.moveTo(0, h)
        for (let i = 0; i < n; i++) ctx.lineTo(i * step, yOf(d[i]))
        ctx.lineTo((n - 1) * step, h); ctx.closePath()
        ctx.fillStyle = Theme.a(col, 0.16); ctx.fill()
        ctx.beginPath()
        for (let i = 0; i < n; i++) { if (i) ctx.lineTo(i * step, yOf(d[i])); else ctx.moveTo(0, yOf(d[0])) }
        ctx.strokeStyle = Theme.a(col, 0.95); ctx.lineWidth = 1.4; ctx.stroke()
    }
}
