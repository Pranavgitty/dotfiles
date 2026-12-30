import QtQuick
import Quickshell
import Quickshell.Hyprland

// Chamfered HUD popup anchored under a bar item. Closes when focus leaves.
PopupWindow {
    id: p
    required property Item anchorItem
    property string title: ""
    property color col: Cyber.cyan
    default property alias content: body.data
    property int pad: 12

    anchor.item: anchorItem
    anchor.rect.y: anchorItem.height + 8
    // centred under the anchor, clamped to the anchor's window so it never leaves the screen
    anchor.rect.x: {
        const win = anchorItem.QsWindow.window, ax = anchorItem.mapToItem(null, 0, 0).x
        let x = anchorItem.width / 2 - width / 2
        if (win) x = Math.max(-ax + 8, Math.min(x, win.width - ax - width - 8))
        return x
    }
    implicitWidth: Math.max(240, body.implicitWidth + pad * 2)
    implicitHeight: body.implicitHeight + pad * 2 + 26
    color: "transparent"
    visible: false

    function toggle() { visible = !visible }
    onVisibleChanged: {
        if (visible) { if (Cyber.openPopup && Cyber.openPopup !== p) Cyber.openPopup.visible = false; Cyber.openPopup = p }
        else if (Cyber.openPopup === p) Cyber.openPopup = null
    }

    HyprlandFocusGrab { windows: [p]; active: p.visible; onCleared: p.visible = false }

    CutFrame {
        anchors.fill: parent; k: 12
        points: [[0, "k"], ["k", 0], ["-40", 0], [-0, 10], [-0, -0], ["30", -0], [0, "-10"]]
        fill: Cyber.a(Cyber.bg, 0.94); stroke: Cyber.a(p.col, 0.8); strokeWidth: 1.2
    }
    HudText { x: 16; y: 8; text: p.title; px: 10; font.bold: true; col: p.col; alpha: 0.9 }
    Rectangle { x: 16; y: 24; width: parent.width - 32; height: 1; color: Cyber.a(p.col, 0.3) }
    Column { id: body; x: p.pad; y: 30; width: parent.width - p.pad * 2; spacing: 4 }
}
