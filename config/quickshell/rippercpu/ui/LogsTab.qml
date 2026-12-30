import QtQuick

// INFO_LOGS tab: holoFrame() around the tail of journalctl, colour-coded by
// severity, with a slow scanline. Refreshes every 3 s while visible.
Item {
    id: tab
    required property Backend be
    property real t: 0

    component GroupLabel: HudText { mono: true; px: 9.5; font.bold: true; col: Theme.red; alpha: 0.85 }
    GroupLabel { x: 0; y: 0; text: "// INFO_LOGS" }

    Timer { interval: 3000; repeat: true; running: tab.visible; triggeredOnStart: true; onTriggered: tab.be.fetchLogs() }

    Item {
        id: frame
        x: 0; y: 20; width: parent.width; height: parent.height - 20
        Rectangle { anchors.fill: parent; color: Qt.rgba(0.02, 0.05, 0.06, 0.55); border.width: 1; border.color: Theme.a(Theme.cyan, 0.5) }
        Rectangle { anchors.fill: parent; anchors.margins: -1.5; color: "transparent"; border.width: 4; border.color: Theme.a(Theme.cyan, 0.15) }
        // corner ticks
        Repeater {
            model: [[0, 0, 1, 1], [1, 0, -1, 1], [0, 1, 1, -1], [1, 1, -1, -1]]
            Item {
                required property var modelData
                x: modelData[0] * frame.width; y: modelData[1] * frame.height
                Rectangle { x: modelData[2] > 0 ? 0 : -1.6; y: modelData[3] > 0 ? 0 : -18; width: 1.6; height: 18; color: Theme.a(Theme.cyan, 0.9) }
                Rectangle { x: modelData[2] > 0 ? 0 : -18; y: modelData[3] > 0 ? 0 : -1.6; width: 18; height: 1.6; color: Theme.a(Theme.cyan, 0.9) }
            }
        }
        Rectangle { x: 0; y: ((tab.t * 1000 / 12) % frame.height); width: parent.width; height: 2; color: Theme.a(Theme.cyan, 0.08) }
        Item {
            x: 10; y: 10; width: parent.width - 20; height: parent.height - 20; clip: true
            readonly property int lh: 15
            readonly property int vis: Math.floor(height / lh)
            readonly property var lines: tab.be.logLines.slice(-vis)
            Repeater {
                model: parent.lines
                HudText {
                    required property string modelData; required property int index
                    x: 6; y: index * 15
                    text: modelData.slice(0, 180); mono: true; px: 8.5; alpha: 0.85
                    col: /error|fail|critical/i.test(modelData) ? Theme.red : (/warn/i.test(modelData) ? Theme.amber : Theme.cyan)
                }
            }
        }
    }
}
