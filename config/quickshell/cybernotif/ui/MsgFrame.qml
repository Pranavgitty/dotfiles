import QtQuick
import QtQuick.Shapes

// drawFrame(): one message frame. Chamfered top-left / bottom-left, grows
// from 122px to 400px wide with a white scan edge, flickers while revealing,
// then decodes its text. Top frame is black; the rest dark gold.
Item {
    id: f
    property real prog: 0
    property string body: ""
    property string app: ""
    property bool isTop: true
    property real alpha: 1
    property real clock: 0

    readonly property real fw: 400
    readonly property real fh: 43
    readonly property real fe: 1 - (1 - Math.min(1, prog)) * (1 - Math.min(1, prog))
    readonly property real af: Math.min(1, prog * 2.6) * alpha
    readonly property real w1: Math.max(122, fw * fe)
    readonly property bool flkOn: !(prog > 0.02 && prog < 0.92) || (Math.sin(clock * 52) > -0.35)
    readonly property real flk: flkOn ? 1 : 0.45
    readonly property color fill: isTop ? NTheme.notifbg : NTheme.goldd
    readonly property real bA: (isTop ? 0.95 : 0.8) * flk
    readonly property real txtA: Math.max(0, Math.min(1, (prog - 0.55) / 0.3)) * alpha

    width: fw + 10; height: fh + 4
    visible: alpha > 0.01

    Shape {
        id: shp
        anchors.fill: parent
        // points relative to (0, 2): u0=0,v0=2 ; chamfers ch=2 cw=5 bc=3
        ShapePath {
            id: sp
            strokeWidth: 1; strokeColor: NTheme.a(NTheme.notiffg, f.bA * f.af)
            fillColor: NTheme.a(f.fill, 0.85 * f.af * f.flk)
            startX: 0; startY: 0
            PathLine { x: 5; y: 2 }
            PathLine { x: f.w1; y: 2 }
            PathLine { x: f.w1; y: 2 + f.fh }
            PathLine { x: 3; y: 2 + f.fh }
            PathLine { x: 0; y: 2 + f.fh - 3 }
            PathLine { x: 0; y: 0 }
        }
        // soft glow stroke
        ShapePath {
            strokeWidth: 2; strokeColor: NTheme.a(NTheme.notiffg, 0.18 * f.af); fillColor: "transparent"
            startX: 0; startY: 0
            PathLine { x: 5; y: 2 }
            PathLine { x: f.w1; y: 2 }
            PathLine { x: f.w1; y: 2 + f.fh }
            PathLine { x: 3; y: 2 + f.fh }
            PathLine { x: 0; y: 2 + f.fh - 3 }
            PathLine { x: 0; y: 0 }
        }
    }
    // scan edge while growing
    Rectangle { visible: f.prog > 0.03 && f.prog < 0.97; x: f.w1 - 0.75; y: 1; width: 1.5; height: f.fh + 2; color: NTheme.a(NTheme.pure, 0.7) }
    Rectangle { visible: f.prog > 0.03 && f.prog < 0.97; x: f.w1 - 0.35; y: 1; width: 0.7; height: f.fh + 2; color: NTheme.a(NTheme.notiffg, 0.5) }

    GlitchText {
        x: 15; y: 2 + f.fh / 2 - height / 2 + 1
        text: f.body; family: NTheme.neue; px: 14; bold: true; col: NTheme.notiffg
        alpha: f.txtA; p: Math.max(0, Math.min(1, (f.prog - 0.55) / 0.4)); clock: f.clock
    }
    Text {
        visible: !f.isTop && f.txtA > 0.01
        x: f.w1 - 5 - width; y: 3
        text: f.app; font.family: NTheme.neue; font.pixelSize: 5; font.bold: true
        color: NTheme.a(NTheme.notifgrey, f.txtA * 0.95)
    }
}
