import QtQuick
import Quickshell
import Quickshell.Networking
import "../common"

Popup {
    id: pp
    title: "NETWORK // " + (Networking.wifiEnabled ? "WIFI ON" : "WIFI OFF")
    readonly property var wifi: [...Networking.devices.values].find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var nets: wifi ? [...wifi.networks.values].sort((a, b) => (b.connected - a.connected) || (b.signalStrength - a.signalStrength)) : []
    property var pending: null
    onVisibleChanged: if (wifi) wifi.scannerEnabled = visible

    Row {
        spacing: 6
        Chip { icon: "󰤨"; label: Networking.wifiEnabled ? "ON" : "OFF"; on: Networking.wifiEnabled; onClicked: Networking.wifiEnabled = !Networking.wifiEnabled }
        Chip { icon: "󰑓"; label: "SCAN"; on: pp.wifi && pp.wifi.scannerEnabled; onClicked: if (pp.wifi) pp.wifi.scannerEnabled = true }
    }
    Item { width: 1; height: 4 }
    Repeater {
        model: ScriptModel { values: pp.nets.slice(0, 12) }
        ListRow {
            required property var modelData
            readonly property int sig: Math.round(modelData.signalStrength * 100)
            icon: modelData.connected ? "󰤨" : (sig > 70 ? "󰤨" : sig > 45 ? "󰤥" : sig > 20 ? "󰤢" : "󰤟")
            text: modelData.name
            hint: (modelData.connected ? "LINKED " : modelData.known ? "SAVED " : "") + sig + "%"
            active: modelData.connected
            onClicked: {
                if (modelData.connected) { modelData.disconnect(); return }
                if (modelData.known || modelData.security === WifiSecurityType.Open) { modelData.connect(); return }
                pp.pending = modelData; psk.text = ""; psk.forceActiveFocus()
            }
        }
    }
    // PSK entry for unknown secured networks
    Column {
        visible: pp.pending !== null; width: parent.width; spacing: 4
        HudText { text: "KEY FOR " + (pp.pending ? pp.pending.name : ""); px: 9; mono: true; col: Cyber.amber }
        Row {
            spacing: 6
            Rectangle {
                width: 170; height: 24; color: Cyber.a(Cyber.cyan, 0.08); border { width: 1; color: Cyber.a(Cyber.cyan, 0.5) }
                TextInput { id: psk; anchors { fill: parent; margins: 4 } echoMode: TextInput.Password; color: Cyber.acc; font.family: Cyber.mono; font.pixelSize: 11; onAccepted: { pp.pending.connectWithPsk(text); pp.pending = null } }
            }
            Chip { icon: "󰌾"; label: "LINK"; col: Cyber.amber; onClicked: psk.accepted() }
            Chip { icon: "󰅖"; col: Cyber.red; onClicked: pp.pending = null }
        }
    }
    HudText { visible: pp.nets.length === 0; text: Networking.wifiEnabled ? "SCANNING..." : "RADIO OFF"; px: 10; mono: true; col: Cyber.dim }
}
