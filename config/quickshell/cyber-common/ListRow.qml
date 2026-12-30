import QtQuick

// One row inside a Popup: icon, text, right-hand hint; hover fill.
Item {
    id: r
    property string icon: ""
    property string text: ""
    property string hint: ""
    property bool active: false
    property color col: Cyber.cyan
    signal clicked()
    width: parent ? parent.width : 220; height: 24
    Rectangle { anchors.fill: parent; color: Cyber.a(r.col, ma.containsMouse ? 0.18 : (r.active ? 0.1 : 0)) }
    Rectangle { visible: r.active; width: 2; height: parent.height; color: r.col }
    HudText { x: 8; text: r.icon; iconFont: true; px: 13; col: r.col; anchors.verticalCenter: parent.verticalCenter }
    HudText { x: 30; text: r.text; px: 11; body: true; font.bold: r.active; col: r.active ? r.col : Cyber.acc; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 30 - hintT.width - 12; elide: Text.ElideRight }
    HudText { id: hintT; anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter } text: r.hint; px: 9; mono: true; col: Cyber.dim }
    MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: r.clicked() }
}
