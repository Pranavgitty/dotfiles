import QtQuick

// A Meter inside the same chamfered frame as Chip, so meter and button
// modules line up with identical padding.
Item {
    id: mc
    property alias frac: m.frac
    property alias col: m.col
    property alias icon: m.icon
    property alias label: m.label
    property alias valText: m.valText
    property alias segs: m.segs
    implicitHeight: 26
    implicitWidth: m.implicitWidth + 20
    signal clicked()
    Rectangle { anchors.fill: parent; color: Cyber.a(m.col, ma.containsMouse ? 0.12 : 0) }
    MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: mc.clicked() }
    Meter { id: m; anchors.centerIn: parent; segs: 8 }
}
