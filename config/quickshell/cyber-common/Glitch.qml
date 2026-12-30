import QtQuick

// gwannon `buttonhover` keyframes as an attachable behaviour: for a
// 0.9 s cycle the target skews 10deg between 61% and 70%, and a thin
// "slice" bar sweeps down through it. `running` loops; `fire()` does one cycle.
Item {
    id: g
    property Item target: parent
    property bool running: false
    property color col: Cyber.cyan
    property real skewDeg: 10

    function fire() { if (Cyber.animations && !anim.running) anim.restart() }

    anchors.fill: target
    z: 100

    Rectangle {
        id: slice
        visible: anim.running
        x: -4; width: g.width + 8; height: 4
        color: Cyber.a(g.col, 0.85)
        border { width: 1; color: Cyber.a(g.col, 0.35) }
    }
    property real shear: 0
    Matrix4x4 { id: sh; matrix: Qt.matrix4x4(1, g.shear, 0, 0,  0, 1, 0, 0,  0, 0, 1, 0,  0, 0, 0, 1) }
    Component.onCompleted: if (target) target.transform = [sh]

    SequentialAnimation {
        id: anim
        loops: g.running ? Animation.Infinite : 1
        running: g.running && Cyber.animations
        ParallelAnimation {
            SequentialAnimation {
                PauseAnimation { duration: Cyber.glitchMs * 0.61 }
                PropertyAction { target: g; property: "shear"; value: -Math.tan(g.skewDeg * Math.PI / 180) }
                PauseAnimation { duration: Cyber.glitchMs * 0.09 }
                PropertyAction { target: g; property: "shear"; value: 0 }
                PauseAnimation { duration: Cyber.glitchMs * 0.30 }
            }
            NumberAnimation { target: slice; property: "y"; from: -slice.height; to: g.height; duration: Cyber.glitchMs; easing.type: Easing.Linear }
        }
    }
}
