import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import "../common"

// Master sink slider (up to 153 %) + one slider per playing app stream.
Popup {
    id: pp
    col: Cyber.cyan; title: "AUDIO // MIXER"; implicitWidth: 320
    readonly property real maxVol: 1.53
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var streams: [...Pipewire.nodes.values].filter(n => n.isStream && (n.type & PwNodeType.AudioOutStream) === PwNodeType.AudioOutStream)
    PwObjectTracker { objects: pp.streams }

    Slider {
        icon: pp.sink && pp.sink.audio && pp.sink.audio.muted ? "󰝟" : "󰕾"; label: "MASTER  " + (pp.sink ? (pp.sink.description || pp.sink.name) : "")
        col: pp.sink && pp.sink.audio && pp.sink.audio.muted ? Cyber.red : Cyber.cyan
        value: pp.sink && pp.sink.audio ? pp.sink.audio.volume : 0; max: pp.maxVol; step: 0.01
        onMoved: v => { if (pp.sink && pp.sink.audio) pp.sink.audio.volume = v }
    }
    Item { width: 1; height: 4 }
    HudText { text: "STREAMS"; px: 9; mono: true; col: Cyber.dim }
    Repeater {
        model: ScriptModel { values: pp.streams }
        Slider {
            required property var modelData
            readonly property string app: modelData.properties["application.name"] || modelData.name
            icon: "󰎈"; label: app + (modelData.properties["media.name"] ? "  ·  " + modelData.properties["media.name"] : "")
            col: modelData.audio && modelData.audio.muted ? Cyber.red : Cyber.amber
            value: modelData.audio ? modelData.audio.volume : 0; max: pp.maxVol; step: 0.01
            onMoved: v => { if (modelData.audio) modelData.audio.volume = v }
        }
    }
    HudText { visible: pp.streams.length === 0; text: "NO ACTIVE STREAMS"; px: 10; mono: true; col: Cyber.dim }
}
