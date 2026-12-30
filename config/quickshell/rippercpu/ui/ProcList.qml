import QtQuick

// drawProcList(): PROCESS / CPU / MEM header, optional pinned selected row,
// then the scrollable list (row-stepped scroll like the original) + scrollbar.
Item {
    id: pl
    required property Backend be
    property int scroll: 0
    property int cursor: -1                 // keyboard cursor index into `rest`

    readonly property int rowH: 32
    readonly property int rowGap: 6
    readonly property int step: rowH + rowGap
    readonly property var pinned: (be.selected > 0) ? (be.selProc || be.procs.find(p => p.pid === be.selected) || null) : null
    readonly property var rest: pinned ? be.procs.filter(p => p.pid !== be.selected) : be.procs
    readonly property real listTop: 18 + (pinned ? rowH + 9 : 0)
    readonly property real lh: height - listTop
    readonly property int vis: Math.max(1, Math.floor(lh / step))
    readonly property int maxS: Math.max(0, rest.length - vis)
    readonly property real cpuHX: width - 92
    readonly property real memHX: width - 26

    function scrollBy(d) { scroll = Math.max(0, Math.min(maxS, scroll + d)) }
    function moveCursor(d) {
        if (rest.length === 0) return
        cursor = Math.max(0, Math.min(rest.length - 1, (cursor < 0 ? (d > 0 ? -1 : rest.length) : cursor) + d))
        if (cursor < scroll) scroll = cursor
        else if (cursor >= scroll + vis) scroll = cursor - vis + 1
    }
    function activateCursor() { if (cursor >= 0 && cursor < rest.length) { be.select(rest[cursor].pid); cursor = -1; scroll = 0 } }
    onMaxSChanged: if (scroll > maxS) scroll = maxS

    HudText { x: 6; y: 0; text: "PROCESS"; mono: true; px: 8.5; col: Theme.cyan; alpha: 0.5 }
    HudText { x: pl.cpuHX - width; y: 0; text: "CPU"; mono: true; px: 8.5; col: Theme.cyan; alpha: 0.5 }
    HudText { x: pl.memHX - width; y: 0; text: "MEM"; mono: true; px: 8.5; col: Theme.cyan; alpha: 0.5 }
    Rectangle { x: 0; y: 13; width: parent.width; height: 1; color: Theme.a(Theme.cyan, 0.2) }

    ProcRow {
        visible: pl.pinned !== null
        y: 18; width: parent.width
        proc: pl.pinned || ({}); selected: true; pinned: true
        cpuHX: pl.cpuHX; memHX: pl.memHX
        onClicked: pl.be.select(pl.pinned.pid)
        onRightClicked: pl.be.requestKill()
    }
    Rectangle { visible: pl.pinned !== null; x: 0; y: pl.listTop - 6; width: parent.width; height: 1; color: Theme.a(Theme.cyan, 0.16) }

    Item {
        id: clip
        x: -3; y: pl.listTop - 3; width: parent.width + 6; height: pl.lh + 6
        clip: true
        Repeater {
            model: Math.min(pl.vis + 1, Math.max(0, pl.rest.length - pl.scroll))
            delegate: ProcRow {
                required property int index
                readonly property int idx: pl.scroll + index
                x: 3; y: 3 + index * pl.step; width: pl.width
                visible: idx < pl.rest.length
                proc: idx < pl.rest.length ? pl.rest[idx] : ({})
                selected: false
                focused: pl.cursor === idx
                cpuHX: pl.cpuHX; memHX: pl.memHX
                onClicked: { pl.be.select(proc.pid); pl.scroll = 0; pl.cursor = -1 }
                onRightClicked: { pl.be.select(proc.pid); pl.scroll = 0; pl.cursor = -1; pl.be.requestKill() }
            }
        }
    }
    // scrollbar
    Rectangle {
        visible: pl.rest.length > pl.vis
        x: parent.width + 4; width: 3
        height: pl.lh * pl.vis / Math.max(1, pl.rest.length)
        y: pl.listTop + (pl.lh - height) * (pl.maxS > 0 ? pl.scroll / pl.maxS : 0)
        color: Theme.a(Theme.cyan, 0.5)
    }
    MouseArea {
        anchors.fill: parent; acceptedButtons: Qt.NoButton
        onWheel: wheel => pl.scrollBy(wheel.angleDelta.y < 0 ? 1 : -1)
    }
}
