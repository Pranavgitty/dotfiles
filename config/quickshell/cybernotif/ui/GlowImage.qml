import QtQuick

// drawIcon(): PNG with additive glow copy and a jitter / band-tear glitch
// while `glitch` > 0.
Item {
    id: gi
    property url source
    property real targetW: 40
    property real alpha: 1
    property real glitch: 0
    property real clock: 0
    readonly property real tt: clock * 1000
    readonly property real jx: glitch > 0.02 ? (Math.sin(tt / 21) * 3 + (Math.sin(tt / 6.5) > 0.82 ? 6 : 0)) * glitch : 0
    readonly property real jy: glitch > 0.02 ? Math.sin(tt / 29) * 1.4 * glitch : 0

    width: targetW; height: img.implicitHeight > 0 ? targetW * img.implicitHeight / img.implicitWidth : targetW
    visible: alpha > 0.01
    Image { id: glow; source: gi.source; width: gi.width; height: gi.height; x: gi.jx; y: gi.jy; opacity: (gi.glitch > 0.02 ? 0.5 : 0.3) * gi.alpha; smooth: true }
    Image { id: img; source: gi.source; width: gi.width; height: gi.height; x: gi.jx; y: gi.jy; opacity: gi.alpha; smooth: true }
    // torn band
    Item {
        visible: gi.glitch > 0.1 && Math.sin(gi.tt / 5) > 0.7
        x: gi.jx + gi.width * 0.07 * gi.glitch; y: gi.height * (0.15 + 0.6 * (Math.sin(gi.tt / 13) * 0.5 + 0.5))
        width: gi.width; height: gi.height * 0.13; clip: true
        Image { source: gi.source; width: gi.width; height: gi.height; y: -parent.y; opacity: gi.alpha }
    }
}
