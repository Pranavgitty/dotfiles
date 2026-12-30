import QtQuick
import Quickshell
import Quickshell.Io
import "../common"

// Notification centre fed by cybernotif's JSON bridge (~/.cache/cyberbar/notifs.json).
Popup {
    id: pp
    col: Cyber.red; implicitWidth: 340
    property bool dnd: false
    property int count: 0
    property var items: []
    title: "COMMS // " + (dnd ? "DND" : count + " MESSAGE" + (count === 1 ? "" : "S"))

    FileView {
        id: fv; path: Quickshell.env("HOME") + "/.cache/cyberbar/notifs.json"; watchChanges: true; printErrors: false
        onFileChanged: reload()
        onLoaded: parse()
        function parse() {
            try { const o = JSON.parse(text()); pp.dnd = !!o.dnd; pp.count = o.count || 0; pp.items = o.items || [] }
            catch (e) { pp.count = 0; pp.items = [] }
        }
    }
    function notif(cmd) { Quickshell.execDetached(["qs", "-c", "cybernotif", "ipc", "call", "notif"].concat(cmd)) }
    function ago(t) { const s = (Date.now() - t) / 1000; return s < 60 ? "now" : s < 3600 ? Math.floor(s / 60) + "m" : s < 86400 ? Math.floor(s / 3600) + "h" : Math.floor(s / 86400) + "d" }

    Item {
        width: parent.width; height: 26
        Chip { anchors.left: parent.left; icon: pp.dnd ? "󰂛" : "󰂚"; label: "DND"; on: pp.dnd; col: Cyber.amber; onClicked: pp.notif(["dnd"]) }
        Chip { anchors.right: parent.right; icon: "󰎟"; label: "CLEAR ALL"; col: Cyber.red; on: pp.count > 0; onClicked: pp.notif(["clear"]) }
    }
    Rectangle { width: parent.width; height: 1; color: Cyber.a(Cyber.red, 0.3) }
    Flickable {
        width: parent.width; height: Math.min(list.implicitHeight, 400); clip: true
        contentHeight: list.implicitHeight; boundsBehavior: Flickable.StopAtBounds
        Column {
            id: list; width: parent.width; spacing: 2
            Repeater {
                model: ScriptModel { values: pp.items }
                Item {
                    required property var modelData
                    width: list.width; height: body.implicitHeight + 22
                    Rectangle { anchors.fill: parent; color: Cyber.a(Cyber.red, ma.containsMouse ? 0.12 : 0.04) }
                    Rectangle { width: 2; height: parent.height; color: Cyber.a(Cyber.red, 0.7) }
                    HudText { x: 10; y: 4; text: parent.modelData.app; px: 9; font.bold: true; col: Cyber.red }
                    HudText { anchors.right: parent.right; anchors.rightMargin: 26; y: 4; text: pp.ago(parent.modelData.born); px: 8; mono: true; col: Cyber.dim }
                    HudText { id: body; x: 10; y: 17; width: parent.width - 36; text: parent.modelData.body || "//"; px: 10; body: true; col: Cyber.acc; wrapMode: Text.WordWrap; maximumLineCount: 3; elide: Text.ElideRight }
                    MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { pp.notif(["activate", String(parent.modelData.id)]); pp.visible = false } }
                    Chip { anchors { right: parent.right; rightMargin: 2; top: parent.top; topMargin: 2 } icon: "󰅖"; col: Cyber.dim; frame: false; implicitWidth: 20; implicitHeight: 20; onClicked: pp.notif(["remove", String(parent.modelData.id)]) }
                }
            }
        }
    }
    HudText { visible: pp.items.length === 0; text: "NO INCOMING TRAFFIC"; px: 10; mono: true; col: Cyber.dim }
}
