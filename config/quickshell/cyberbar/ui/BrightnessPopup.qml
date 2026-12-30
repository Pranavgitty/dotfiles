import QtQuick
import Quickshell
import "../common"

Popup {
    id: pp
    required property var stats
    col: Cyber.amber; title: "OPTICS // BRIGHTNESS"; implicitWidth: 280
    Slider {
        icon: "󰃟"; label: "BACKLIGHT"; col: Cyber.amber
        value: pp.stats.brightness / 100; max: 1; step: 0.01
        onMoved: v => pp.stats.setBrightnessPct(Math.round(v * 100))
    }
}
