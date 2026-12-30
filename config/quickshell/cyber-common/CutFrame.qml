import QtQuick
import QtQuick.Shapes

// GPU-drawn polygon frame mirroring CSS `clip-path: polygon(...)`.
// `points` is a list of [x, y] where each coordinate is either a number
// (px, negative = from the far edge) or a string "60%" / "60%-25" / "100%-10".
// Default shape: gwannon's cut top-left / bottom-right chamfer.
Item {
    id: f
    property var points: [[0, "k"], ["k", 0], [-0, 0], [-0, "-k"], ["-k", -0], [0, -0]]
    property real k: 8                    // chamfer size used by the "k" tokens
    property color fill: Cyber.a(Cyber.bg, 0.85)
    property color stroke: Cyber.cyan
    property real strokeWidth: 1
    property real glowWidth: 0            // extra soft outline (hover)

    function res(v, total) {
        if (typeof v === "number") return v < 0 || Object.is(v, -0) ? total + v : v
        let s = String(v), neg = false
        if (s.startsWith("-")) { neg = true; s = s.slice(1) }
        let out = 0
        if (s === "k") out = f.k
        else {
            const m = s.match(/^([\d.]+)%(?:-([\d.]+))?(?:\+([\d.]+))?$/)
            out = m ? total * parseFloat(m[1]) / 100 - (m[2] ? parseFloat(m[2]) : 0) + (m[3] ? parseFloat(m[3]) : 0) : parseFloat(s)
        }
        return neg ? total - out : out
    }
    readonly property var pts: points.map(p => Qt.point(res(p[0], width), res(p[1], height)))

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: f.fill
            strokeColor: f.glowWidth > 0 ? Cyber.a(f.stroke, 0.35) : "transparent"
            strokeWidth: f.strokeWidth + f.glowWidth
            joinStyle: ShapePath.MiterJoin
            startX: f.pts.length ? f.pts[0].x : 0; startY: f.pts.length ? f.pts[0].y : 0
            PathPolyline { path: f.pts.concat(f.pts.length ? [f.pts[0]] : []) }
        }
        ShapePath {
            fillColor: "transparent"
            strokeColor: f.stroke
            strokeWidth: f.strokeWidth
            joinStyle: ShapePath.MiterJoin
            startX: f.pts.length ? f.pts[0].x : 0; startY: f.pts.length ? f.pts[0].y : 0
            PathPolyline { path: f.pts.concat(f.pts.length ? [f.pts[0]] : []) }
        }
    }
}
