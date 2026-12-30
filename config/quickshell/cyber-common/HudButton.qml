import QtQuick

// Chamfered chip button with hover glow, optional gwannon-style corner tag
// ("R-25") and a one-shot glitch on click.
Item {
    id: b
    property string label: ""
    property string icon: ""
    property string tag: ""
    property bool active: false
    property color col: Cyber.cyan
    signal clicked()
    property bool hovered: ma.containsMouse
    readonly property color c: hovered ? Cyber.hover : col

    implicitWidth: row.implicitWidth + 22; implicitHeight: 24

    CutFrame {
        anchors.fill: parent; k: 6
        fill: Cyber.mul(b.c, 0.18, b.active ? 0.6 : (b.hovered ? 0.5 : 0.3))
        stroke: Cyber.a(b.c, b.active || b.hovered ? 1 : 0.7)
        strokeWidth: b.hovered ? 1.3 : 0.9
        glowWidth: b.hovered ? 3 : 0
    }
    Row {
        id: row; anchors.centerIn: parent; spacing: 6
        HudText { visible: b.icon !== ""; text: b.icon; iconFont: true; px: 13; col: b.c; anchors.verticalCenter: parent.verticalCenter }
        HudText { visible: b.label !== ""; text: b.label; px: 11; font.bold: true; col: b.c; anchors.verticalCenter: parent.verticalCenter }
    }
    HudText { visible: b.tag !== ""; text: b.tag; px: 6; mono: true; col: b.c; alpha: 0.7; anchors { right: parent.right; bottom: parent.bottom; rightMargin: 8; bottomMargin: 1 } }
    Glitch { id: gl; col: b.c }
    MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { gl.fire(); b.clicked() } }
}
