import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland

// MESSAGES hud (notifmessages.ts): tilted panel listing notification history
// grouped by app; click a row for that app's messages as chat bubbles, click
// a bubble to open it. Toggled with `qs -c cybernotif ipc call hud toggle`.
PanelWindow {
    id: hud
    required property NotifStore st
    property bool shown: false

    // ---------------------------------------------------------- geometry (plane 464 x 472, yaw -16 pitch 5 roll 1)
    readonly property int iconW: 64
    readonly property int pw0: 400
    readonly property int header: 48
    readonly property int rowH: 50
    readonly property int rowGap: 6
    readonly property int maxRows: 7
    readonly property int footerH: 24
    readonly property int pw: iconW + pw0
    readonly property int ph: header + maxRows * (rowH + rowGap) + footerH + 8
    readonly property int footerY: header + maxRows * (rowH + rowGap) + 6
    readonly property int visibleH: maxRows * (rowH + rowGap)
    readonly property real yaw: -16 * Math.PI / 180
    readonly property real pitch: 5 * Math.PI / 180
    readonly property real roll: 1 * Math.PI / 180
    readonly property real focal: 1600
    readonly property real dist: 1600
    readonly property real pad: 26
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
    readonly property real planeW: bounds.maxX - bounds.minX + 2 * pad
    readonly property real planeH: bounds.maxY - bounds.minY + 2 * pad
    readonly property var mtx: {
        const cY = Math.cos(yaw), sY = Math.sin(yaw), cP = Math.cos(pitch), sP = Math.sin(pitch), cR = Math.cos(roll), sR = Math.sin(roll)
        const offX = pad - bounds.minX, offY = pad - bounds.minY
        const t1 = Qt.matrix4x4(1, 0, 0, -pw / 2, 0, 1, 0, -ph / 2, 0, 0, 1, 0, 0, 0, 0, 1)
        const ry = Qt.matrix4x4(cY, 0, sY, 0, 0, 1, 0, 0, -sY, 0, cY, 0, 0, 0, 0, 1)
        const rx = Qt.matrix4x4(1, 0, 0, 0, 0, cP, -sP, 0, 0, sP, cP, 0, 0, 0, 0, 1)
        const tz = Qt.matrix4x4(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, dist, 0, 0, 0, 1)
        const pr = Qt.matrix4x4(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 1 / focal, 0)
        const rr = Qt.matrix4x4(cR, -sR, 0, 0, sR, cR, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1)
        const to = Qt.matrix4x4(1, 0, 0, offX, 0, 1, 0, offY, 0, 0, 1, 0, 0, 0, 0, 1)
        const z0 = Qt.matrix4x4(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1)
        return z0.times(to).times(rr).times(pr).times(tz).times(rx).times(ry).times(t1)
    }

    // ---------------------------------------------------------- window
    visible: shown
    anchors { top: true; left: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "cybernotif-hud"
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    readonly property int marginL: 18
    readonly property int marginT: 156
    implicitWidth: marginL + planeW + 10
    implicitHeight: marginT + planeH + 10

    // ---------------------------------------------------------- state
    property string view: "main"        // main | detail
    property string selectedApp: ""
    property real animProg: 0
    property real scroll: 0
    property real clock: 0

    function toggle() {
        if (shown && view === "detail") { view = "main"; selectedApp = ""; scroll = 0; return }
        shown = !shown
        if (shown) { animProg = 0; view = "main"; selectedApp = ""; scroll = 0; loop.running = true; root.forceActiveFocus() }
    }
    function close() { shown = false }
    // same rules as the popup: auto-close after lifetimeMs of no interaction,
    // and any click outside the panel (via the non-consuming Hyprland bind) closes it
    property bool pointerInside: false
    Timer { id: idle; interval: NTheme.lifetimeMs; running: hud.shown && !hud.pointerInside; onTriggered: hud.close() }
    function touch() { idle.restart() }
    function clickOutside() { if (shown && !pointerInside) close() }
    readonly property string flag: Quickshell.env("XDG_RUNTIME_DIR") + "/cybernotif.hud"
    onShownChanged: Quickshell.execDetached(["sh", "-c", shown ? 'touch "' + flag + '"' : 'rm -f "' + flag + '"'])
    function openApp(app) { view = "detail"; selectedApp = app; animProg = 0.25; loop.running = true; scroll = maxOff }
    Timer { id: loop; interval: 16; repeat: true; running: false; onTriggered: { hud.clock += 0.016; if (hud.animProg < 1) hud.animProg = Math.min(1, hud.animProg + 0.04); else if (hud.clock > 6) loop.running = false } }
    Timer { interval: 90; repeat: true; running: hud.shown; onTriggered: glitch.tick() }
    function clamp(n) { return Math.max(0, Math.min(1, n)) }
    readonly property real pa: 1

    // groups (one per app, newest first) and detail rows (oldest at top) are
    // recomputed explicitly on history changes: reading a ListModel inside a
    // binding trips Qt's binding-loop detector.
    property var groups: []
    property var detail: []
    function rebuild() {
        const g = {}, order = []
        for (let i = 0; i < st.history.count; i++) {
            const m = st.history.get(i), key = m.app || "UNKNOWN"
            if (!g[key]) { g[key] = { app: key, last: m, count: 0, born: m.born }; order.push(key) }
            g[key].count++
            if (m.born > g[key].born) { g[key].last = m; g[key].born = m.born }
        }
        groups = order.map(k => g[k]).sort((a, b) => b.born - a.born)
        const out = []
        for (let i = st.history.count - 1; i >= 0; i--) { const m = st.history.get(i); if (m.app === selectedApp) out.push(m) }
        detail = out.map(m => {
            const body = m.body || "//"
            const idealW = 100 + Math.min(body.length * 4, 286)
            const fw = Math.min(pw0 - 70, Math.max(117, idealW - 3))
            const cpl = Math.max(4, Math.floor((fw - 12) / 8))
            const lines = Math.max(1, Math.ceil(body.length / cpl))
            const fh = Math.max(36, 18 + lines * 22 + 10)
            return { id: m.id, body: body, fw: fw, fh: fh, cpl: cpl, lines: lines }
        })
    }
    Connections { target: st.history; function onCountChanged() { hud.rebuild() } function onDataChanged() { hud.rebuild() } }
    onSelectedAppChanged: rebuild()
    Component.onCompleted: rebuild()
    readonly property real contentH: view === "detail" ? detail.reduce((a, d) => a + d.fh + rowGap, 0) : groups.length * (rowH + rowGap)
    readonly property real maxOff: Math.max(0, contentH - visibleH)
    onMaxOffChanged: if (scroll > maxOff) scroll = maxOff
    function scrollBy(d) { scroll = Math.max(0, Math.min(maxOff, scroll + d)) }

    Item {
        id: root
        anchors.fill: parent
        focus: true
        Keys.onPressed: e => { if (e.key === Qt.Key_Escape) { if (hud.view === "detail") hud.toggle(); else hud.close(); e.accepted = true } else if (e.key === Qt.Key_M) { hud.toggle(); e.accepted = true } }

        Item {
            id: plane
            x: hud.marginL; y: hud.marginT
            width: hud.pw; height: hud.ph
            transform: Matrix4x4 { matrix: hud.mtx }
            // pointer-inside tracking for the click-outside / idle rules
            MouseArea { x: hud.iconW + 10; y: hud.header - 19; width: hud.pw0 - 14; height: hud.footerY + 33 - (hud.header - 19); hoverEnabled: true; acceptedButtons: Qt.NoButton; onContainsMouseChanged: hud.pointerInside = containsMouse; onPositionChanged: hud.touch() }

            // badge icon
            Image { source: Qt.resolvedUrl("../assets/icons/file.png"); height: 90; width: 90 * 133 / 179; x: 42 - width / 2; y: -24; opacity: hud.clamp(hud.animProg * 6); smooth: true }

            // panel background
            Rectangle { x: hud.iconW + 10; y: hud.header - 19; width: hud.pw0 - 14; height: hud.footerY + 2 - (hud.header - 19); color: NTheme.a(NTheme.panelbg, 0.94); opacity: hud.animProg > 0 ? 1 : 0 }
            Rectangle { x: hud.iconW + 10; y: hud.header - 19; width: hud.pw0 - 14; height: hud.footerY + 2 - (hud.header - 19); color: NTheme.a(NTheme.notiftitle, 0.02); border.width: 1; border.color: Qt.rgba(60 / 255, 100 / 255, 130 / 255, 0.1) }

            // data corruption: drifting bands + glitch blocks
            Item {
                id: glitch
                x: hud.iconW; y: 0; width: hud.pw0; height: hud.ph
                readonly property var palette: ["#2D2328", "#37282D", "#233237", "#412D23", "#32262A", "#281E32", "#A01E19", "#781412"]
                function tick() { if (Math.random() < 0.18) { const b = blocks.itemAt(Math.floor(Math.random() * blocks.count)); if (b) { b.x = Math.random() * width; b.y = Math.random() * height; b.width = 6 + Math.random() * 40; b.height = 2 + Math.random() * 6; b.color = palette[Math.floor(Math.random() * palette.length)]; b.opacity = 0.55 } } if (Math.random() < 0.06) { band.y = Math.random() * height; band.height = 4 + Math.random() * 14; band.x = (Math.random() - 0.5) * 12; band.opacity = 0.35 } }
                Rectangle { id: band; width: parent.width; opacity: 0; color: Qt.rgba(60 / 255, 45 / 255, 50 / 255, 1); Behavior on opacity { NumberAnimation { duration: 260 } } onOpacityChanged: if (opacity > 0.3) fade.restart(); Timer { id: fade; interval: 120; onTriggered: band.opacity = 0 } }
                Repeater { id: blocks; model: 6; Rectangle { opacity: 0; Behavior on opacity { NumberAnimation { duration: 200 } } onOpacityChanged: if (opacity > 0.5) bf.restart(); Timer { id: bf; interval: 140; onTriggered: parent.opacity = 0 } } }
                // scanlines
                Column { spacing: 3; y: 0; Repeater { model: Math.floor(hud.ph / 4); Rectangle { required property int index; width: glitch.width; height: 1; color: Qt.rgba(80 / 255, 30 / 255, 25 / 255, 0.008 + 0.005 * Math.sin(index * 0.32)) } } }
            }

            // header: ✉ MESSAGES [> APP]
            Item {
                opacity: hud.clamp((hud.animProg - 0.10) * 5)
                readonly property color mC: NTheme.notiftitle
                Text { x: hud.iconW + 22; y: 16 - 11; text: ""; font.family: NTheme.icon; font.pixelSize: 13; color: NTheme.a(parent.mC, 0.9) }
                Text { x: hud.iconW + 42; y: 16 - 15; text: "MESSAGES"; font.family: NTheme.rajdhani; font.pixelSize: 18; font.bold: true; color: parent.mC; style: Text.Outline; styleColor: NTheme.a(parent.mC, 0.25) }
                Text { visible: hud.view === "detail"; x: hud.iconW + 110; y: 16 - 9; text: ">"; font.family: NTheme.roboto; font.pixelSize: 11; font.bold: true; color: parent.mC }
                Text { visible: hud.view === "detail"; x: hud.iconW + 122; y: 16 - 9; text: hud.selectedApp; font.family: NTheme.roboto; font.pixelSize: 11; font.bold: true; color: parent.mC }
                // underline bars
                Rectangle { visible: hud.view !== "detail"; x: hud.iconW + 16; y: 26; width: 112; height: 2; color: NTheme.a(parent.mC, 0.75) }
                Rectangle { visible: hud.view === "detail"; x: hud.iconW + 12; y: 26; width: 93; height: 2; color: NTheme.a(parent.mC, 0.75) }
                Rectangle { visible: hud.view === "detail"; x: hud.iconW + 119; y: 26; width: Math.max(40, hud.selectedApp.length * 7); height: 2; color: NTheme.a(parent.mC, 0.75) }
                Rectangle { x: hud.view === "detail" ? hud.iconW + 123 + Math.max(40, hud.selectedApp.length * 7) : hud.iconW + 138; y: 26.5; width: hud.iconW + hud.pw0 - 8 - x; height: 1.2; color: NTheme.a(NTheme.overlay, 0.4) }
            }

            // list area (clipped)
            Item {
                id: list
                x: hud.iconW + 10; y: hud.header - 12; width: hud.pw0 - 12; height: hud.footerY - 4 - y
                clip: true
                MouseArea { anchors.fill: parent; acceptedButtons: Qt.NoButton; onWheel: w => { hud.scrollBy(w.angleDelta.y < 0 ? 30 : -30); hud.touch() } }

                // main view: one row per app
                Repeater {
                    model: hud.view === "main" ? hud.groups : []
                    Item {
                        id: row
                        required property var modelData; required property int index
                        x: 14; y: hud.header + index * (hud.rowH + hud.rowGap) - hud.scroll - list.y
                        width: hud.pw0 - 44; height: hud.rowH
                        opacity: hud.clamp((hud.animProg - 0.25 - index * 0.06) / 0.2)
                        readonly property bool hov: rma.containsMouse
                        Shape { visible: row.hov; anchors.fill: parent; ShapePath { strokeWidth: 1; strokeColor: NTheme.a(NTheme.amber, 0.7); fillColor: "transparent"; startX: 7; startY: 1; PathLine { x: row.width; y: 1 } PathLine { x: row.width; y: row.height - 10 } PathLine { x: row.width - 7; y: row.height - 3 } PathLine { x: 10; y: row.height - 3 } PathLine { x: 5; y: row.height } PathLine { x: 0; y: row.height } PathLine { x: 0; y: 8 } PathLine { x: 7; y: 1 } } }
                        Rectangle { x: 0; y: row.height - 1; width: row.width; height: 0.5; color: NTheme.a(NTheme.msggrey, 0.2) }
                        Text { x: 6; y: 16 - 12; text: row.modelData.app; font.family: NTheme.title; font.pixelSize: 14; font.bold: true; color: row.hov ? NTheme.amber : NTheme.msggrey }
                        Text { x: 6; y: 39 - 11; text: (row.modelData.last.body || "//").slice(0, 36); font.family: NTheme.title; font.pixelSize: 12; font.bold: true; color: NTheme.a(NTheme.msggrey, 0.55) }
                        Text { anchors.right: parent.right; anchors.rightMargin: 8; y: 6; text: row.modelData.count > 1 ? "×" + row.modelData.count : ""; font.family: NTheme.mono; font.pixelSize: 9; color: NTheme.a(NTheme.msggrey, 0.6) }
                        MouseArea { id: rma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: hud.openApp(row.modelData.app) }
                    }
                }
                // detail view: chat bubbles
                Repeater {
                    model: hud.view === "detail" ? hud.detail : []
                    Item {
                        id: bub
                        required property var modelData; required property int index
                        readonly property real yPos: { let a = 0; for (let i = 0; i < index; i++) a += hud.detail[i].fh + hud.rowGap; return a }
                        x: 14; y: hud.header + yPos - hud.scroll - list.y
                        width: modelData.fw; height: modelData.fh
                        opacity: hud.clamp((hud.animProg - 0.25 - (hud.detail.length - 1 - index) * 0.04) / 0.15)
                        readonly property bool hov: bma.containsMouse
                        Shape {
                            anchors.fill: parent
                            ShapePath { strokeWidth: bub.hov ? 1.5 : 0.8; strokeColor: NTheme.a(NTheme.dock, bub.hov ? 1 : 0.7); fillColor: NTheme.a(NTheme.dock, bub.hov ? 0.28 : 0.2); startX: 7; startY: 1; PathLine { x: bub.width; y: 1 } PathLine { x: bub.width; y: bub.height - 10 } PathLine { x: bub.width - 7; y: bub.height - 3 } PathLine { x: 10; y: bub.height - 3 } PathLine { x: 5; y: bub.height } PathLine { x: 0; y: bub.height } PathLine { x: 0; y: 8 } PathLine { x: 7; y: 1 } }
                        }
                        Column {
                            x: 6; y: 17 - 12; spacing: 22 - 14
                            Repeater { model: bub.modelData.lines; Text { required property int index; text: bub.modelData.body.slice(index * bub.modelData.cpl, (index + 1) * bub.modelData.cpl); font.family: NTheme.play; font.pixelSize: 14; color: NTheme.a(NTheme.dock, 0.85) } }
                        }
                        MouseArea { id: bma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { hud.st.histActivate(bub.modelData.id); if (hud.detail.length === 0) hud.toggle() } }
                    }
                }
                Text { visible: (hud.view === "main" ? hud.groups.length : hud.detail.length) === 0; x: 12; y: 26; text: hud.view === "main" ? "NO RECENT ALERTS" : "NO MESSAGES"; font.family: NTheme.mono; font.pixelSize: 11; color: NTheme.a(NTheme.msggrey, 0.5) }
                // scrollbar
                Rectangle { visible: hud.contentH > hud.visibleH; x: list.width - 6; y: 16; width: 2; height: hud.visibleH - 8; color: NTheme.a(NTheme.dimred, 0.3) }
                Rectangle { visible: hud.contentH > hud.visibleH; x: list.width - 6; width: 2; height: Math.max(8, (hud.visibleH - 8) * hud.visibleH / Math.max(1, hud.contentH)); y: 16 + (hud.maxOff > 0 ? hud.scroll / hud.maxOff : 0) * (hud.visibleH - 8 - height); color: NTheme.a(NTheme.overlay, 0.9) }
            }

            // footer
            Item {
                opacity: hud.clamp((hud.animProg - 0.30) * 5)
                Rectangle { x: hud.iconW + 12; y: hud.footerY; width: hud.pw0 - 14; height: 1.5; color: NTheme.a(NTheme.overlay, 0.6) }
                Item {
                    visible: hud.groups.length > 0
                    x: hud.iconW + 12; y: hud.footerY + 2; width: 118; height: 29
                    readonly property color dc: dma.containsMouse ? NTheme.notiflbl : NTheme.overlay
                    Text { x: 2; y: 22 - 10; text: ""; font.family: NTheme.icon; font.pixelSize: 12; color: NTheme.a(parent.dc, 0.9) }
                    Text { x: 18; y: 22 - 9; text: hud.view === "detail" ? "DISMISS ALL" : "DISMISS"; font.family: NTheme.roboto; font.pixelSize: 10; font.bold: true; color: NTheme.a(parent.dc, 0.85) }
                    MouseArea { id: dma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { hud.st.histDismiss(hud.view === "detail" ? hud.selectedApp : ""); if (hud.view === "detail") hud.toggle() } }
                }
                Keycap { x: hud.iconW + 326; y: hud.footerY + 7; label: "M" }
                Text { x: hud.iconW + 358; y: hud.footerY + 22 - 9; text: "CLOSE"; font.family: NTheme.roboto; font.pixelSize: 10; font.bold: true; color: NTheme.notifred; style: Text.Outline; styleColor: NTheme.a(NTheme.notifred, 0.3) }
                MouseArea { x: hud.iconW + 320; y: hud.footerY + 2; width: 80; height: 29; cursorShape: Qt.PointingHandCursor; onClicked: hud.close() }
            }
        }
    }
}
