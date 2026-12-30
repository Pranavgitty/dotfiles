import QtQuick

// Top strip: "NN CPU · NN MEM" readouts with tick dashes, centred tab bar,
// and temp / clock / memory + uptime / load on the right.
Item {
    id: hd
    required property Backend be
    property var tabs: [["PROC_LIST", "task"], ["SYS_INFO", "system"], ["INFO_LOGS", "logs"]]
    property string tab: "task"
    signal tabPicked(string id)

    readonly property real memF: be.memT > 0 ? be.memU / be.memT : 0
    height: 60

    Rectangle { x: 28; y: 26; width: parent.width - 56; height: 1; color: Theme.a(Theme.red, 0.55) }

    // pair(): big number + small label + 6 dashes
    component Pair: Item {
        property string num: "0"
        property string lab: "CPU"
        property color col: Theme.amber
        width: n.width + 8 + l.width + 14
        height: 34
        HudText { id: n; y: 0; text: parent.num; px: 23; font.bold: true; col: parent.col; alpha: 0.98; glow: 0.4 }
        HudText { id: l; x: n.width + 8; y: 8; text: parent.lab; px: 12; font.bold: true; col: parent.col; alpha: 0.8 }
        Row {
            y: 30; spacing: 2
            Repeater { model: 6; Rectangle { required property int index; width: index < 3 ? 7 : 3; height: 2; color: Theme.a(parent.parent.col, index < 3 ? 0.8 : 0.25) } }
        }
    }
    Row {
        x: 34; y: -4; spacing: 34
        Pair { num: String(hd.be.cpu); lab: "CPU"; col: Theme.amber }
        Pair { num: String(Math.round(hd.memF * 100)); lab: "MEM"; col: Theme.cyan }
    }

    // tabs
    Row {
        anchors.horizontalCenter: parent.horizontalCenter; y: 0; spacing: 30
        Repeater {
            model: hd.tabs
            delegate: Item {
                required property var modelData
                readonly property bool active: hd.tab === modelData[1]
                readonly property bool hv: tma.containsMouse
                readonly property color tcol: active ? Theme.cyan : (hv ? Qt.rgba(1, 0.55, 0.5, 1) : Theme.red)
                width: tt.width; height: 28
                Rectangle { visible: parent.hv && !parent.active; x: -8; y: 0; width: parent.width + 16; height: 28; color: Theme.a(parent.tcol, 0.08) }
                HudText { id: tt; y: 3; text: parent.modelData[0]; px: 13; font.bold: true; col: parent.tcol; alpha: parent.active ? 0.98 : (parent.hv ? 0.9 : 0.72) }
                Rectangle { visible: parent.active; y: 23; width: parent.width; height: 2; color: Theme.a(Theme.cyan, 0.95) }
                MouseArea { id: tma; anchors.fill: parent; anchors.margins: -10; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: hd.tabPicked(parent.modelData[1]) }
            }
        }
    }

    // right readouts
    HudText {
        anchors.right: parent.right; anchors.rightMargin: 34; y: 4
        text: (hd.be.temp ? hd.be.temp + "°C" : "—") + "    " + (hd.be.mhz ? (hd.be.mhz / 1000).toFixed(2) + "GHz" : "—") + "    " + (hd.be.memU / 1048576).toFixed(1) + "/" + (hd.be.memT / 1048576).toFixed(1) + "G"
        px: 15; font.bold: true; col: Theme.amber; alpha: 0.92
    }
    HudText {
        anchors.right: parent.right; anchors.rightMargin: 34; y: 31
        text: "UP " + hd.be.uptime + "   LOAD " + hd.be.load
        mono: true; px: 9; col: Theme.dim; alpha: 0.6
    }
}
