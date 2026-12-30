import QtQuick

// Horizontal HUD slider: chamfered track, segment fill, draggable, wheel.
// `value` is 0..max (max may exceed 1 for over-amplified volume).
Item {
    id: s
    property real value: 0
    property real max: 1
    property real step: 0.05
    property color col: Cyber.cyan
    property string label: ""
    property string icon: ""
    property string valText: Math.round(value * 100) + "%"
    signal moved(real v)

    implicitHeight: 34; width: parent ? parent.width : 240
    readonly property real f: Math.max(0, Math.min(1, value / max))

    function setFrom(x) { moved(Math.max(0, Math.min(max, Math.round((x / track.width) * max / step) * step))) }

    HudText { id: ic; x: 2; y: 0; text: s.icon; iconFont: true; px: 13; col: s.col; visible: s.icon !== "" }
    HudText { x: s.icon !== "" ? 22 : 2; y: 2; text: s.label; px: 9; mono: true; col: s.col; alpha: 0.9; width: parent.width - 60; elide: Text.ElideRight }
    HudText { anchors.right: parent.right; anchors.rightMargin: 2; y: 1; text: s.valText; px: 11; mono: true; font.bold: true; col: s.col }

    Item {
        id: track; x: 2; y: 18; width: parent.width - 4; height: 12
        CutFrame { anchors.fill: parent; k: 4; fill: Cyber.a(s.col, 0.08); stroke: Cyber.a(s.col, 0.45); strokeWidth: 0.8 }
        Rectangle { x: 2; y: 3; height: 6; width: Math.max(0, (parent.width - 4) * s.f); color: Cyber.a(s.col, 0.85) }
        // 100% tick when max > 1
        Rectangle { visible: s.max > 1; x: 2 + (parent.width - 4) / s.max; y: 0; width: 1; height: parent.height; color: Cyber.a(Cyber.red, 0.8) }
        Rectangle { x: 2 + (parent.width - 4) * s.f - 2; y: -2; width: 4; height: parent.height + 4; color: s.col }
        MouseArea {
            anchors.fill: parent; anchors.margins: -6; cursorShape: Qt.SizeHorCursor
            onPressed: e => s.setFrom(e.x - 6); onPositionChanged: e => { if (pressed) s.setFrom(e.x - 6) }
            onWheel: e => s.moved(Math.max(0, Math.min(s.max, s.value + (e.angleDelta.y > 0 ? s.step : -s.step))))
        }
    }
}
