import QtQuick

// Horizontal CyberArch "health bar": N segments, filled up to `frac`, the
// last lit segment breathes, value text to the right.
Item {
    id: m
    property real frac: 0
    property color col: Cyber.amber
    property string icon: ""
    property string label: "CPU"
    property string valText: ""
    property int segs: 10
    property int segW: 5
    property int segH: 10
    property int gap: 2

    readonly property real f: Math.max(0, Math.min(1, frac))
    readonly property int lit: Math.round(f * segs)
    implicitWidth: row.implicitWidth; implicitHeight: 24

    Behavior on frac { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }

    Row {
        id: row; spacing: 6; anchors.verticalCenter: parent.verticalCenter
        HudText { visible: m.icon !== ""; text: m.icon; iconFont: true; px: 13; col: m.col; anchors.verticalCenter: parent.verticalCenter }
        HudText { text: m.label; px: 9; mono: true; font.bold: true; col: m.col; alpha: 0.85; anchors.verticalCenter: parent.verticalCenter }
        Row {
            spacing: m.gap; anchors.verticalCenter: parent.verticalCenter
            Repeater {
                model: m.segs
                Rectangle {
                    required property int index
                    readonly property bool on: index < m.lit
                    readonly property bool edge: index === m.lit - 1
                    width: m.segW; height: m.segH
                    color: Cyber.a(on ? m.col : Cyber.segOff, on ? 0.9 : 0.45)
                    SequentialAnimation on opacity {
                        running: edge && Cyber.animations; loops: Animation.Infinite; alwaysRunToEnd: true
                        NumberAnimation { to: 0.45; duration: 500 } NumberAnimation { to: 1; duration: 500 }
                    }
                }
            }
        }
        HudText { text: m.valText; px: 11; mono: true; font.bold: true; col: m.col; anchors.verticalCenter: parent.verticalCenter }
    }
}
