import QtQuick
import QtQuick.Shapes

// keycap(): 24px square key with cyan neon border and a bold letter.
Item {
    id: k
    property string label: "E"
    property real alpha: 1
    property real dx: 0
    width: 24; height: 24
    visible: alpha > 0.01
    Rectangle { anchors.fill: parent; color: Qt.rgba(0.02, 0.06, 0.07, 0.55 * k.alpha); border.width: 1; border.color: NTheme.a(NTheme.notiflbl, 0.95 * k.alpha) }
    Rectangle { anchors.fill: parent; anchors.margins: -1.5; color: "transparent"; border.width: 3; border.color: NTheme.a(NTheme.notiflbl, 0.25 * k.alpha) }
    Text { anchors.centerIn: parent; anchors.horizontalCenterOffset: k.dx; text: k.label; font.family: NTheme.title; font.pixelSize: 13; font.bold: true; color: NTheme.a(NTheme.notiflbl, k.alpha); style: Text.Outline; styleColor: NTheme.a(NTheme.notiflbl, 0.3 * k.alpha) }
}
