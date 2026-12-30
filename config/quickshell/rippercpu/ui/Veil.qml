import QtQuick
import QtQuick.Shapes

// The full-screen veil behind the monitor: dark base + pulsing radial tint
// (USER.sysveil). Drawn with Qt Quick Shapes (GPU) so it is present from the
// first frame; the original's ±6 % edge pulse modulates opacity on the shared
// 14 fps clock.
Item {
    id: v
    property real t: 0
    opacity: 0.97 + 0.03 * Math.sin(t * 2)
    readonly property color c: Theme.veil
    readonly property real reach: Math.hypot(width, height) / 2

    Rectangle { anchors.fill: parent; color: Qt.rgba(0.015, 0.02, 0.03, 0.42) }
    Shape {
        anchors.fill: parent
        ShapePath {
            strokeWidth: -1
            fillGradient: RadialGradient {
                centerX: v.width / 2; centerY: v.height / 2
                focalX: v.width / 2; focalY: v.height / 2
                centerRadius: v.reach * 0.98; focalRadius: v.reach * 0.16
                GradientStop { position: 0;   color: Qt.rgba(v.c.r * 0.08, v.c.g * 0.08, v.c.b * 0.08, 0.46) }
                GradientStop { position: 0.5; color: Qt.rgba(v.c.r * 0.2,  v.c.g * 0.2,  v.c.b * 0.2,  0.68) }
                GradientStop { position: 1;   color: Qt.rgba(v.c.r * 0.62, v.c.g * 0.62, v.c.b * 0.62, 0.92) }
            }
            startX: 0; startY: 0
            PathLine { x: v.width; y: 0 }
            PathLine { x: v.width; y: v.height }
            PathLine { x: 0; y: v.height }
            PathLine { x: 0; y: 0 }
        }
    }
}
