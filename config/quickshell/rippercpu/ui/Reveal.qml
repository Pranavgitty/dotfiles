import QtQuick

// warpReveal(): while `intro` is between 0 and 1 the content is drawn as
// horizontally jittered slices with red/cyan split band lines and a sliding
// edge line; at 1 the content is shown directly.
Item {
    id: rv
    property real intro: 0
    property Item content: null
    property real seed: 0

    readonly property bool full: intro >= 0.999
    readonly property real ease: full ? 1 : intro * intro * (3 - 2 * intro)
    readonly property real dec: full ? 0 : 1 - ease
    readonly property real slideX: full ? 0 : -26 * dec
    readonly property int slices: 24
    readonly property int bands: 9

    function nz(k) { const s = Math.floor(seed * 55); const x = Math.sin(s * 12.9 + k * 78.2) * 43758.5; return x - Math.floor(x) }
    function shiftAt(v) { return full ? 0 : (nz(Math.floor(v / (height / bands)) + 1) * 2 - 1) * 50 * dec * dec }

    onContentChanged: if (content) { content.parent = holder }
    Item { id: holder; anchors.fill: parent }

    ShaderEffectSource { id: src; sourceItem: holder; hideSource: !rv.full; live: false; visible: false }

    Repeater {
        model: rv.full ? 0 : rv.slices
        ShaderEffectSource {
            required property int index
            readonly property real v0: index * rv.height / rv.slices
            sourceItem: holder; live: true
            sourceRect: Qt.rect(0, v0, rv.width, rv.height / rv.slices)
            x: rv.slideX + rv.shiftAt(v0); y: v0
            width: rv.width; height: rv.height / rv.slices
            opacity: 0.35 + 0.65 * rv.ease
        }
    }
    // band split lines
    Repeater {
        model: rv.full ? 0 : rv.bands - 1
        Item {
            required property int index
            readonly property real v: (index + 1) * rv.height / rv.bands
            readonly property real off: 3 + rv.dec * 6
            Rectangle { x: 14 - parent.off; y: parent.v; width: rv.width - 28; height: 1.6; color: Theme.a(Theme.red, rv.dec * 0.6) }
            Rectangle { x: 14 + parent.off; y: parent.v; width: rv.width - 28; height: 1.6; color: Theme.a(Theme.cyan, rv.dec * 0.6) }
        }
    }
    Rectangle {
        visible: !rv.full
        x: 14 + rv.slideX; y: 0; width: 2.4; height: rv.height
        color: Qt.rgba(Theme.cyan.r + (1 - Theme.cyan.r) * 0.75, Theme.cyan.g + (1 - Theme.cyan.g) * 0.75, Theme.cyan.b + (1 - Theme.cyan.b) * 0.75, rv.dec * 0.85)
    }
}
