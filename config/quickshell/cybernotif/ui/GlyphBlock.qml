import QtQuick

// glyphBlock(): 7×4 grid of tiny hex-ish glyphs in dark red with echoes.
Item {
    id: gb
    property real alpha: 1
    readonly property string gly: "ABCDEF0123456789#%&/<>*=+|"
    function line(row) { let s = ""; for (let c = 0; c < 7; c++) s += gly[(row * 7 + c * 3 + row * 7) % gly.length]; return s }
    visible: alpha > 0.01
    width: 24; height: 26
    Repeater {
        model: [[-2, 0, 0.1], [2, 0, 0.1], [0, -2, 0.1], [0, 2, 0.1], [-1, 0, 0.12], [1, 0, 0.12], [0.3, 0.3, 0.8], [0, 0, 1]]
        Column {
            required property var modelData
            x: modelData[0]; y: modelData[1]; spacing: 2.5
            Repeater {
                model: 4
                Text { required property int index; text: gb.line(index); font.family: NTheme.mono; font.pixelSize: 4; font.letterSpacing: 0.8; color: NTheme.a(NTheme.glyphcol, parent.modelData[2] * 0.7 * gb.alpha) }
            }
        }
    }
}
