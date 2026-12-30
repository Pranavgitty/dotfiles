import QtQuick

// The tilted notification plane (makePlane w700 h650 yaw -13 pitch 3 roll 0.1
// focal 1600 dist 1600 pad 32) with the header cluster, message stack and
// keycaps laid out in plane coordinates exactly like notifpopup.ts.
Item {
    id: pop
    required property NotifStore st

    // ---------------------------------------------------------- plane / projection
    readonly property real pw: 700
    readonly property real ph: 650
    readonly property real yaw: -13 * Math.PI / 180
    readonly property real pitch: 3 * Math.PI / 180
    readonly property real roll: 0.1 * Math.PI / 180
    readonly property real focal: 1600
    readonly property real dist: 1600
    readonly property real pad: 32
    function rawProject(u, v) {
        const lx = u - pw / 2, ly = v - ph / 2
        const x = lx * Math.cos(yaw), z = -lx * Math.sin(yaw)
        const y2 = ly * Math.cos(pitch) - z * Math.sin(pitch), z2 = ly * Math.sin(pitch) + z * Math.cos(pitch) + dist
        const sx = focal * x / z2, sy = focal * y2 / z2
        return [sx * Math.cos(roll) - sy * Math.sin(roll), sx * Math.sin(roll) + sy * Math.cos(roll)]
    }
    readonly property var bounds: {
        const c = [[0, 0], [pw, 0], [pw, ph], [0, ph]].map(p => rawProject(p[0], p[1]))
        const xs = c.map(p => p[0]), ys = c.map(p => p[1])
        return { minX: Math.min(...xs), minY: Math.min(...ys), maxX: Math.max(...xs), maxY: Math.max(...ys) }
    }
    readonly property real offX: pad - bounds.minX
    readonly property real offY: pad - bounds.minY
    readonly property real planeW: bounds.maxX - bounds.minX + 2 * pad
    readonly property real planeH: bounds.maxY - bounds.minY + 2 * pad
    readonly property var mtx: {
        const cY = Math.cos(yaw), sY = Math.sin(yaw), cP = Math.cos(pitch), sP = Math.sin(pitch), cR = Math.cos(roll), sR = Math.sin(roll)
        const t1 = Qt.matrix4x4(1, 0, 0, -pw / 2, 0, 1, 0, -ph / 2, 0, 0, 1, 0, 0, 0, 0, 1)
        const ry = Qt.matrix4x4(cY, 0, sY, 0, 0, 1, 0, 0, -sY, 0, cY, 0, 0, 0, 0, 1)
        const rx = Qt.matrix4x4(1, 0, 0, 0, 0, cP, -sP, 0, 0, sP, cP, 0, 0, 0, 0, 1)
        const tz = Qt.matrix4x4(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, dist, 0, 0, 0, 1)
        const pr = Qt.matrix4x4(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 1 / focal, 0)
        const rr = Qt.matrix4x4(cR, -sR, 0, 0, sR, cR, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1)
        const to = Qt.matrix4x4(1, 0, 0, offX, 0, 1, 0, offY, 0, 0, 1, 0, 0, 0, 0, 1)
        // z is zeroed after projection: Qt Quick's 2D scene graph clips vertices
        // outside its shallow depth range, but only x/y/w matter for the warp.
        const z0 = Qt.matrix4x4(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1)
        return z0.times(to).times(rr).times(pr).times(tz).times(rx).times(ry).times(t1)
    }

    width: planeW; height: planeH

    // ---------------------------------------------------------- easing helpers
    readonly property real intro: st.intro
    readonly property real clock: st.clock
    function clamp(n) { return Math.max(0, Math.min(1, n)) }
    function easeOut(t) { return 1 - (1 - clamp(t)) * (1 - clamp(t)) }
    function seg(v, a, b) { return clamp((v - a) / (b - a)) }
    function beep(p) { if (p <= 0) return 0; if (p >= 1) return 1; const strobe = Math.sin(clock * 44) * 0.5 + 0.5; return clamp(p * 1.3) * (strobe > (1 - p) ? 1 : 0.16) }
    function softg(p) { if (p <= 0) return 0; if (p >= 1) return 1; const dip = Math.sin(clock * 30) > 0.86 ? 0.55 : 1; return easeOut(clamp(p * 1.1)) * dip }

    readonly property real pA: seg(intro, 0, 0.30)
    readonly property real aA: beep(pA)
    readonly property real pB: seg(intro, 0.22, 0.48)
    readonly property real pC: seg(intro, 0.52, 0.74)
    readonly property real aC: beep(pC)
    readonly property real pN: seg(intro, 0.58, 0.80)
    readonly property real stackA: st.closing ? clamp(intro * 1.4) : 1
    readonly property real rA: seg(intro, 0.8, 1) * stackA
    readonly property int cx: 68
    readonly property int fw: 400
    readonly property int basev: 74
    readonly property int fh: 43
    readonly property real lastY: st.count > 0 ? st.model.get(st.count - 1).y : 0
    readonly property real lowY: basev + Math.max(0, lastY) + fh + 12
    readonly property string firstApp: st.count > 0 ? st.model.get(0).app : ""

    Item {
        id: plane
        width: pop.pw; height: pop.ph
        transform: Matrix4x4 { matrix: pop.mtx }
        visible: pop.easeOut(pop.intro) > 0.004 && pop.st.count > 0

        GlyphBlock { x: -15; y: 2; alpha: pop.aA * 0.9 }
        GlitchText { x: 20; y: 9 - 6; text: "CONNECTION 201.89.43"; family: NTheme.orbitron; px: 7; bold: true; col: NTheme.glyphcol; alpha: pop.aA; p: pop.pA; glow: 0.4; clock: pop.clock }
        GlowImage { x: -24; y: 35; source: Qt.resolvedUrl("../assets/icons/notif.png"); targetW: 42; alpha: pop.aA; glitch: 1 - pop.pA; clock: pop.clock }
        GlowImage { x: 3; y: 23; source: Qt.resolvedUrl("../assets/icons/file.png"); targetW: 76; alpha: pop.softg(pop.pB); glitch: (1 - pop.pB) * 0.5; clock: pop.clock }
        GlowImage { x: 67; y: 16; source: Qt.resolvedUrl("../assets/icons/message.png"); targetW: 30; alpha: pop.aC; glitch: 1 - pop.pC; clock: pop.clock }
        GlitchText { x: pop.cx + 32; y: 36 - 13; text: pop.st.count > 1 ? "NEW MESSAGES" : "NEW MESSAGE"; family: NTheme.navine; px: 15; bold: true; col: NTheme.notifheads; alpha: pop.aC; p: pop.pC; glow: 0.5; clock: pop.clock }
        GlitchText { x: pop.cx + 2; y: 63 - 17; text: pop.firstApp; family: NTheme.navine; px: 20; bold: true; col: NTheme.notiftitle; alpha: pop.clamp(pop.pN * 1.3); p: pop.pN; glow: 0.45; clock: pop.clock }

        Repeater {
            model: pop.st.model
            MsgFrame {
                required property var model
                required property int index
                x: pop.cx + 5; y: pop.basev + Math.max(0, model.y) - 2
                prog: model.prog; body: model.text; app: model.app; isTop: index === 0
                alpha: pop.stackA * (model.out ? pop.clamp(1 - (pop.st.now - model.out) / 240) : 1)
                clock: pop.clock
            }
        }

        // READ MESSAGE / DISMISS keycaps
        Keycap { x: pop.cx + pop.fw - 24; y: pop.lowY; label: "E"; alpha: pop.rA; dx: -1 }
        GlitchText { x: pop.cx + pop.fw - 34; y: pop.lowY + 15 - 10; align: "r"; text: "READ MESSAGE"; family: NTheme.title; px: 12; bold: true; col: NTheme.notiflbl; alpha: pop.rA; p: 1; glow: 0.7 }
        Keycap { x: pop.cx + pop.fw - 165; y: pop.lowY; label: "X"; alpha: pop.rA }
        GlitchText { x: pop.cx + pop.fw - 175; y: pop.lowY + 15 - 10; align: "r"; text: "DISMISS"; family: NTheme.title; px: 12; bold: true; col: NTheme.notiflbl; alpha: pop.rA; p: 1; glow: 0.7 }
    }
}
