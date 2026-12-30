import QtQuick

// gwannon `hr` keyframes: a 1px rule that every `Cyber.glitchLongMs`
// briefly jumps into a jagged polygon (two frames, red/cyan split).
Item {
    id: hr
    property color col: Cyber.divider
    property color hot: Cyber.red
    property bool running: Cyber.animations
    implicitHeight: 14

    readonly property var jag: [[0, 3], [8, 12], [13, 12], [22, 7], [42, 6], [49, 2], [-0, 2], [-0, 4], [49, 4], [42, 8], [22, 9], [13, 14], [8, 14], [0, 5]]
    property bool jagged: false

    Rectangle { visible: !hr.jagged; y: 7; width: parent.width; height: 1; color: hr.col }
    CutFrame { visible: hr.jagged; anchors.fill: parent; points: hr.jag; fill: Cyber.a(hr.hot, 0.6); stroke: Cyber.cyan; strokeWidth: 0.8 }

    SequentialAnimation {
        running: hr.running; loops: Animation.Infinite
        PauseAnimation { duration: Cyber.glitchLongMs }
        PropertyAction { target: hr; property: "jagged"; value: true }
        PauseAnimation { duration: 60 }
        PropertyAction { target: hr; property: "jagged"; value: false }
        PauseAnimation { duration: 90 }
        PropertyAction { target: hr; property: "jagged"; value: true }
        PauseAnimation { duration: 40 }
        PropertyAction { target: hr; property: "jagged"; value: false }
    }
}
