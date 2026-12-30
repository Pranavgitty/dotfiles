import QtQuick
import Quickshell
import Quickshell.Bluetooth
import "../common"

Popup {
    id: pp
    readonly property var ad: Bluetooth.defaultAdapter
    title: "BLUETOOTH // " + (ad && ad.enabled ? "ONLINE" : "OFFLINE")
    readonly property var devs: ad ? [...ad.devices.values].filter(d => d.name !== "" && !/^([0-9A-F]{2}-){5}[0-9A-F]{2}$/i.test(d.name)).sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired)) : []
    onVisibleChanged: if (ad) ad.discovering = visible && ad.enabled

    Row {
        spacing: 6
        Chip { icon: "󰂯"; label: pp.ad && pp.ad.enabled ? "ON" : "OFF"; on: pp.ad && pp.ad.enabled; onClicked: if (pp.ad) pp.ad.enabled = !pp.ad.enabled }
        Chip { icon: "󰑓"; label: "SCAN"; on: pp.ad && pp.ad.discovering; onClicked: if (pp.ad) pp.ad.discovering = !pp.ad.discovering }
    }
    Item { width: 1; height: 4 }
    Repeater {
        model: ScriptModel { values: pp.devs.slice(0, 12) }
        ListRow {
            required property var modelData
            icon: modelData.icon.includes("audio") ? "󰋋" : modelData.icon.includes("phone") ? "󰏲" : modelData.icon.includes("watch") ? "󰖉" : modelData.icon.includes("input") ? "󰌌" : "󰂯"
            text: modelData.name
            hint: modelData.connected ? ("LINKED" + (modelData.batteryAvailable ? " " + Math.round(modelData.battery * 100) + "%" : ""))
                : modelData.state === BluetoothDeviceState.Connecting ? "LINKING" : modelData.paired ? "PAIRED" : "NEW"
            active: modelData.connected
            onClicked: modelData.connected ? modelData.disconnect() : (modelData.paired ? modelData.connect() : modelData.pair())
        }
    }
    HudText { visible: pp.devs.length === 0; text: "NO DEVICES"; px: 10; mono: true; col: Cyber.dim }
}
