import QtQuick
import Quickshell.Services.UPower
import "../common"

// Battery readout (time to empty / full, rate, health) + power profile selector.
Popup {
    id: pp
    col: Cyber.neon
    implicitWidth: 300
    readonly property var dev: UPower.displayDevice
    readonly property bool charging: dev && dev.state === UPowerDeviceState.Charging
    readonly property bool full: dev && dev.state === UPowerDeviceState.FullyCharged
    title: "POWER CELL // " + (dev ? Math.round(dev.percentage * 100) + "%" : "N/A")

    function fmt(sec) { if (!sec || sec <= 0) return "--"; const h = Math.floor(sec / 3600), m = Math.round((sec % 3600) / 60); return (h ? h + "h " : "") + m + "m" }

    Column {
        width: parent.width; spacing: 2
        HudText { text: pp.full ? "FULLY CHARGED" : pp.charging ? "CHARGING // FULL IN " + pp.fmt(pp.dev.timeToFull) : "DISCHARGING // " + pp.fmt(pp.dev ? pp.dev.timeToEmpty : 0) + " REMAINING"; px: 11; font.bold: true; col: pp.charging || pp.full ? Cyber.neon : Cyber.amber }
        HudText { visible: pp.dev && pp.dev.changeRate > 0; text: "DRAW  " + (pp.dev ? pp.dev.changeRate.toFixed(1) : 0) + " W"; px: 9; mono: true; col: Cyber.dim }
        HudText { visible: pp.dev && pp.dev.healthSupported; text: "HEALTH  " + (pp.dev ? Math.round(pp.dev.healthPercentage) : 0) + "%"; px: 9; mono: true; col: Cyber.dim }
    }
    Meter { frac: pp.dev ? pp.dev.percentage : 0; col: pp.charging || pp.full ? Cyber.neon : (pp.dev && pp.dev.percentage < 0.2 ? Cyber.red : Cyber.amber); label: "CELL"; segs: 18; segW: 8; valText: pp.dev ? Math.round(pp.dev.percentage * 100) + "%" : "" }
    Item { width: 1; height: 6 }
    HudText { text: "POWER MODE"; px: 9; mono: true; col: Cyber.dim }
    ListRow { icon: "󰌪"; text: "Power saver";  col: Cyber.neon;  active: PowerProfiles.profile === PowerProfile.PowerSaver;  onClicked: PowerProfiles.profile = PowerProfile.PowerSaver }
    ListRow { icon: "󰾅"; text: "Balanced";     col: Cyber.cyan;  active: PowerProfiles.profile === PowerProfile.Balanced;    onClicked: PowerProfiles.profile = PowerProfile.Balanced }
    ListRow { visible: PowerProfiles.hasPerformanceProfile; icon: "󰓅"; text: "Performance"; col: Cyber.red; active: PowerProfiles.profile === PowerProfile.Performance; onClicked: PowerProfiles.profile = PowerProfile.Performance }
}
