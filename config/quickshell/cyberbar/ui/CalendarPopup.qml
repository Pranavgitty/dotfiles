import QtQuick
import "../common"

// Month grid calendar with prev/next, today highlighted.
Popup {
    id: pp
    col: Cyber.amber
    implicitWidth: 7 * 30 + pad * 2
    property date shown: new Date()
    readonly property date today: new Date()
    title: "CHRONO // " + Qt.formatDate(shown, "MMMM yyyy").toUpperCase()
    onVisibleChanged: if (visible) shown = new Date()

    readonly property var cells: {
        const y = shown.getFullYear(), m = shown.getMonth()
        const first = new Date(y, m, 1), start = (first.getDay() + 6) % 7   // Monday first
        const days = new Date(y, m + 1, 0).getDate(), out = []
        for (let i = 0; i < 42; i++) { const d = i - start + 1; out.push(d >= 1 && d <= days ? d : 0) }
        return out
    }
    function isToday(d) { return d > 0 && d === today.getDate() && shown.getMonth() === today.getMonth() && shown.getFullYear() === today.getFullYear() }

    Row {
        spacing: 6
        Chip { icon: "󰅁"; onClicked: pp.shown = new Date(pp.shown.getFullYear(), pp.shown.getMonth() - 1, 1) }
        Chip { icon: "󰃭"; label: "TODAY"; col: Cyber.amber; onClicked: pp.shown = new Date() }
        Chip { icon: "󰅂"; onClicked: pp.shown = new Date(pp.shown.getFullYear(), pp.shown.getMonth() + 1, 1) }
    }
    Item { width: 1; height: 4 }
    Grid {
        columns: 7
        Repeater { model: ["MO", "TU", "WE", "TH", "FR", "SA", "SU"]
            Item { required property string modelData; width: 30; height: 18; HudText { anchors.centerIn: parent; text: parent.modelData; px: 8; mono: true; col: Cyber.dim } } }
        Repeater {
            model: pp.cells
            Item {
                required property int modelData
                width: 30; height: 24
                CutFrame { visible: pp.isToday(parent.modelData); anchors { fill: parent; margins: 2 } k: 4; fill: Cyber.a(Cyber.amber, 0.85); stroke: Cyber.amber }
                HudText { anchors.centerIn: parent; text: parent.modelData > 0 ? parent.modelData : ""; px: 11; mono: true; font.bold: pp.isToday(parent.modelData); col: pp.isToday(parent.modelData) ? Cyber.ink : Cyber.acc }
            }
        }
    }
}
