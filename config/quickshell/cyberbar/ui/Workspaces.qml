import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../common"

// Workspace cells drawn as chamfered chips; active = solid red with a
// one-shot skew glitch on switch (gwannon buttonhover).
Row {
    id: ws
    spacing: 4
    readonly property var focused: Hyprland.focusedWorkspace
    Repeater {
        model: ScriptModel { values: [...Hyprland.workspaces.values].filter(w => w.id > 0).sort((a, b) => a.id - b.id) }
        Item {
            id: cell
            required property var modelData
            readonly property bool active: ws.focused && modelData.id === ws.focused.id
            width: 26; height: 22
            CutFrame {
                anchors.fill: parent; k: 5
                fill: cell.active ? Cyber.a(Cyber.red, 0.9) : Cyber.a(Cyber.red, 0.12)
                stroke: Cyber.a(Cyber.red, cell.active ? 1 : 0.55)
            }
            HudText { anchors.centerIn: parent; text: cell.modelData.id; px: 11; font.bold: true; col: cell.active ? Cyber.ink : Cyber.red }
            Glitch { id: gl; col: Cyber.cyan }
            onActiveChanged: if (active) gl.fire()
            MouseArea { anchors.fill: parent; onClicked: cell.modelData.activate() }
        }
    }
}
