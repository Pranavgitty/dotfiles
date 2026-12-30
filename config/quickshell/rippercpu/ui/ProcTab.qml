import QtQuick

// PROC_LIST tab: core array, memory / network / storage tiles and the
// process list with the FORCE KILL button.
Item {
    id: tab
    required property Backend be
    property alias list: plist

    readonly property real mw: width
    readonly property real memF: be.memT > 0 ? be.memU / be.memT : 0
    function gb(kb) { return (kb / 1048576).toFixed(1) + "G" }

    component GroupLabel: HudText { mono: true; px: 9.5; font.bold: true; col: Theme.red; alpha: 0.85 }

    // ---- // CORE ARRAY
    GroupLabel { x: 0; y: 0; text: "// CORE ARRAY" }
    Row {
        id: cores
        readonly property int n: Math.max(1, tab.be.cores.length)
        readonly property real sw: Math.min(120, (tab.mw - (n - 1) * 14) / n)
        anchors.horizontalCenter: parent.horizontalCenter; y: 14; spacing: 14
        Repeater {
            model: tab.be.cores
            Slot { required property var modelData; required property int index; width: cores.sw; height: 62; label: "C" + index; value: modelData + "%"; frac: modelData / 100; col: Theme.amber; hot: modelData > 85 }
        }
    }

    // ---- // MEMORY  |  // NETWORK
    readonly property real m3: (mw / 2 - 40 - 28) / 3
    readonly property real nx: mw / 2 + 20
    readonly property real n2: (mw / 2 - 20 - 14) / 2
    GroupLabel { x: 0; y: 92; text: "// MEMORY" }
    Slot { x: 0; y: 106; width: tab.m3; height: 62; label: "USED"; value: tab.gb(tab.be.memU); frac: tab.memF; col: Theme.cyan }
    Slot { x: tab.m3 + 14; y: 106; width: tab.m3; height: 62; label: "CACHE"; value: tab.gb(tab.be.memCache); frac: tab.be.memT > 0 ? tab.be.memCache / tab.be.memT : 0; col: Theme.cyan }
    Slot { x: (tab.m3 + 14) * 2; y: 106; width: tab.m3; height: 62; label: "SWAP"; value: tab.be.swapT ? tab.gb(tab.be.swapU) : "—"; frac: tab.be.swapT ? tab.be.swapU / tab.be.swapT : 0; col: Theme.cyan }

    GroupLabel { x: tab.nx; y: 92; text: "// NETWORK" }
    Slot { x: tab.nx; y: 106; width: tab.n2; height: 62; label: "UPLINK"; value: tab.be.up; frac: -1; col: Theme.amber }
    Slot { x: tab.nx + tab.n2 + 14; y: 106; width: tab.n2; height: 62; label: "DOWNLINK"; value: tab.be.down; frac: -1; col: Theme.cyan }
    Graph { x: tab.nx; y: 174; width: tab.n2; height: 44; data: tab.be.upHist; maxV: Math.max(1, ...tab.be.upHist); col: Theme.amber }
    Graph { x: tab.nx + tab.n2 + 14; y: 174; width: tab.n2; height: 44; data: tab.be.downHist; maxV: Math.max(1, ...tab.be.downHist); col: Theme.cyan }

    // ---- // STORAGE
    GroupLabel { x: 0; y: 184; text: "// STORAGE" }
    Repeater {
        model: tab.be.disks.slice(0, 2)
        Slot {
            required property var modelData; required property int index
            x: index * (tab.m3 + 14); y: 198; width: tab.m3; height: 44
            label: modelData.mount.slice(0, 10); value: Math.round(modelData.frac * 100) + "%"; frac: modelData.frac
            col: modelData.frac > 0.9 ? Theme.red : Theme.cyan; hot: modelData.frac > 0.9
        }
    }

    // ---- // PROCESSES
    readonly property real py: 264
    GroupLabel { x: 0; y: tab.py; text: "// PROCESSES" }
    HudButton {
        x: tab.mw - 150; y: tab.py - 6; width: 150; height: 26
        label: tab.be.selected > 0 ? (tab.be.armed ? "CONFIRM KILL" : "FORCE KILL") : "SELECT A PROC"
        icon: tab.be.selected > 0 ? "" : ""
        active: tab.be.selected > 0; pulse: tab.be.armed; col: Theme.red
        onClicked: tab.be.requestKill()
    }
    ProcList {
        id: plist
        be: tab.be
        x: 0; y: tab.py + 26; width: tab.mw; height: parent.height - y
    }
}
