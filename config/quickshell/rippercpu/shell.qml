//@ pragma UseQApplication
pragma ComponentBehavior: Bound

// RipperCPU — CyberArch-Shell's "SYSTEM MONITOR" process manager, recreated
// for Quickshell. Runs as its own one-shot `qs -c rippercpu` instance:
// a full-screen OVERLAY layer surface that ignores the exclusive zone (no
// tiling impact), grabs the keyboard, and quits on Escape.

import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Io
import "ui"

ShellRoot {
    id: root

    FontLoader { source: Qt.resolvedUrl("assets/fonts/Quantico-Regular.ttf") }
    FontLoader { source: Qt.resolvedUrl("assets/fonts/Quantico-Bold.ttf") }
    FontLoader { source: Qt.resolvedUrl("assets/fonts/Tektur-Variable.ttf") }

    Backend { id: be }

    // `qs -c rippercpu ipc call hud close` — animated close from the launcher script
    IpcHandler { target: "hud"; function close(): void { if (winLoader.item) winLoader.item.close() } function tab(name: string): void { if (winLoader.item) winLoader.item.tab = name } }

    // The window is created once Hyprland tells us which monitor is focused
    // (the IPC answer arrives shortly after startup); after 400 ms we fall
    // back to the first screen so the HUD always appears.
    property bool fallback: false
    Timer { interval: 400; running: true; onTriggered: root.fallback = true }
    readonly property var targetScreen: {
        const m = Hyprland.focusedMonitor
        if (m) {
            if (m.screen) return m.screen
            const byName = Quickshell.screens.find(s => s.name === m.name)
            if (byName) return byName
        }
        return fallback ? Quickshell.screens[0] : null
    }

    LazyLoader {
        id: winLoader
        loading: false
        active: root.targetScreen !== null
        component: PanelWindow {
        id: win
        screen: root.targetScreen
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "rippercpu"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        // ---- open / close animation (original: 60 ms frames, 0.2 / 0.26 per frame)
        property real intro: 0
        property bool closing: false
        Behavior on intro { enabled: Theme.animations; NumberAnimation { duration: win.closing ? 240 : 300 } }
        Component.onCompleted: { intro = 1; hud.forceActiveFocus() }
        function close() {
            if (closing) return
            closing = true; intro = 0
            quitTimer.start()
        }
        Timer { id: quitTimer; interval: Theme.animations ? 260 : 0; onTriggered: Qt.quit() }

        // ---- idle frame clock (~14 fps) for ladders / scanline, and the
        // onFrame() lerp (0.16 per frame) that smooths the gauge levels.
        property real t: 0
        property real aCpu: 0
        property real aMem: 0
        Timer {
            interval: 70; repeat: true; running: true
            onTriggered: {
                win.t += 0.07
                const tc = be.cpu / 100, tm = be.memT > 0 ? be.memU / be.memT : 0
                if (Math.abs(tc - win.aCpu) > 0.002) win.aCpu += (tc - win.aCpu) * 0.16
                if (Math.abs(tm - win.aMem) > 0.002) win.aMem += (tm - win.aMem) * 0.16
            }
        }

        property string tab: "task"

        Veil { anchors.fill: parent; t: win.t; visible: win.intro > 0.02 }

        Reveal {
            id: reveal
            anchors.fill: parent
            intro: win.intro
            seed: win.t
            content: hud
        }

        Item {
            id: hud
            width: win.width; height: win.height
            focus: true

            // geometry from createModal(): X = Y = 12, w = W-24, h = H-24
            readonly property real ox: 12
            readonly property real oy: 12
            readonly property real ow: width - 24
            readonly property real oh: height - 24
            readonly property real mx: ox + 350
            readonly property real mw: ow - 700
            readonly property real cy: oy + 150

            Header {
                id: header
                be: be; tab: win.tab
                x: hud.ox + 12; y: hud.oy + 22; width: hud.ow - 24
                onTabPicked: id => { win.tab = id; if (id === "logs") be.fetchLogs() }
            }

            Ladder { x: hud.ox + 70 - 40; y: hud.oy + 190 - 30; height: hud.oh - 400 + 30; frac: win.aCpu; col: Theme.amber; icon: ""; label: "CPU"; valText: String(be.cpu); mirror: false; t: win.t }
            Ladder { x: hud.ox + hud.ow - 100 - width + 40 + colW; y: hud.oy + 190 - 30; height: hud.oh - 400 + 30; frac: win.aMem; col: Theme.cyan; icon: ""; label: "MEM"; valText: String(Math.round(win.aMem * 100)); mirror: true; t: win.t }

            ProcTab { id: procTab; be: be; visible: win.tab === "task"; x: hud.mx; y: hud.cy; width: hud.mw; height: hud.oy + hud.oh - 46 - y }
            SysInfoTab { be: be; visible: win.tab === "system"; x: hud.mx; y: hud.cy; width: hud.mw; height: hud.oy + hud.oh - 46 - y }
            LogsTab { be: be; visible: win.tab === "logs"; x: hud.mx; y: hud.cy; width: hud.mw; height: hud.oy + hud.oh - 46 - y; t: win.t }

            // footer hint / notices
            HudText {
                x: hud.ox + 46; y: hud.oy + hud.oh - 30
                mono: true; px: 9; alpha: be.notice !== "" ? 0.95 : 0.5
                col: be.notice !== "" ? (be.notice.startsWith("KILLED") ? Theme.cyan : Theme.red) : Theme.dim
                text: be.notice !== "" ? "// " + be.notice
                    : be.armed ? "CLICK / ENTER again to FORCE KILL PID " + be.selected + " · ESC cancels"
                    : win.tab === "task" ? "SCROLL processes · ↑↓ / CLICK select · RIGHT-CLICK / DEL arms kill · TAB switches · ESC closes"
                    : win.tab === "logs" ? "journalctl -n 200 · auto-refresh · TAB switches · ESC closes"
                    : "TAB switches · ESC closes"
            }
            HudText {
                anchors.right: parent.right; anchors.rightMargin: hud.ox + 46; y: hud.oy + hud.oh - 30
                mono: true; px: 9; col: Theme.dim; alpha: 0.35
                text: "RIPPERCPU // " + be.procCount + " PROCS"
            }

            // ---- keyboard model (Escape is the only key the original handled)
            readonly property var tabOrder: ["task", "system", "logs"]
            function cycleTab(d) { const i = tabOrder.indexOf(win.tab); win.tab = tabOrder[(i + d + tabOrder.length) % tabOrder.length]; if (win.tab === "logs") be.fetchLogs() }
            Keys.onPressed: event => {
                const k = event.key
                if (k === Qt.Key_Escape) {
                    if (be.armed) be.armed = false
                    else win.close()
                } else if (k === Qt.Key_Tab || k === Qt.Key_Right) cycleTab(1)
                else if (k === Qt.Key_Backtab || k === Qt.Key_Left) cycleTab(-1)
                else if (win.tab === "task") {
                    const l = procTab.list
                    if (k === Qt.Key_Down || k === Qt.Key_J) l.moveCursor(1)
                    else if (k === Qt.Key_Up || k === Qt.Key_K) l.moveCursor(-1)
                    else if (k === Qt.Key_PageDown) l.scrollBy(l.vis)
                    else if (k === Qt.Key_PageUp) l.scrollBy(-l.vis)
                    else if (k === Qt.Key_Return || k === Qt.Key_Enter || k === Qt.Key_Space) { if (be.armed) be.requestKill(); else if (l.cursor >= 0) l.activateCursor() }
                    else if (k === Qt.Key_Delete || k === Qt.Key_X) { if (l.cursor >= 0) l.activateCursor(); if (be.selected > 0) be.requestKill() }
                    else if (k === Qt.Key_Backspace) be.clearSelection()
                    else return
                } else return
                event.accepted = true
            }
        }
    }
    }
}
