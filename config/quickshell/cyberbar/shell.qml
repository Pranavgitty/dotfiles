//@ pragma UseQApplication
pragma ComponentBehavior: Bound

// CyberBar — Cyberpunk-2077 top panel for Hyprland, built on cyber-common.
// Run: qs -c cyberbar     Reload: qs -c cyberbar ipc call bar reload

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Networking
import Quickshell.Bluetooth
import Quickshell.Services.Pipewire
import Quickshell.Services.Mpris
import "common"
import "ui"

ShellRoot {
    id: root
    Stats { id: st }
    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property real vol: sink && sink.audio ? sink.audio.volume : 0
    readonly property bool muted: sink && sink.audio ? sink.audio.muted : false
    function setVol(d) { if (sink && sink.audio) sink.audio.volume = Math.max(0, Math.min(1.53, sink.audio.volume + d * 0.05)) }

    readonly property var player: Mpris.players.values.find(p => p.isPlaying) ?? Mpris.players.values[0] ?? null
    readonly property var wifiDev: [...Networking.devices.values].find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var wifiNet: wifiDev ? [...wifiDev.networks.values].find(n => n.connected) ?? null : null
    readonly property var wired: [...Networking.devices.values].find(d => d.type === DeviceType.Wired && d.connected) ?? null
    readonly property var btAd: Bluetooth.defaultAdapter
    readonly property var btConn: btAd ? [...btAd.devices.values].filter(d => d.connected) : []
    signal togglePopup(string name)   // "wifi" | "bt" | "power" — from IPC / keybinds

    property string clock: ""
    Timer { interval: 1000; running: true; repeat: true; triggeredOnStart: true; onTriggered: root.clock = Qt.formatDateTime(new Date(), "ddd dd MMM  HH:mm") }

    // Transparent full-screen catcher: any click outside an open popup closes it.
    Variants {
        model: Quickshell.screens
        PanelWindow {
            required property var modelData
            screen: modelData
            visible: Cyber.openPopup !== null
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.namespace: "cyberbar-veil"
            color: "transparent"
            MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onPressed: if (Cyber.openPopup) Cyber.openPopup.visible = false }
        }
    }

    Variants {
        model: Quickshell.screens
        PanelWindow {
            id: win
            required property var modelData
            screen: modelData
            anchors { top: true; left: true; right: true }
            implicitHeight: 46
            color: "transparent"
            WlrLayershell.namespace: "cyberbar"
            exclusiveZone: 42

            Connections {
                target: root
                function onTogglePopup(name) {
                    if (win.screen.name !== (Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : win.screen.name)) return
                    ({ wifi: wifiPop, bt: btPop, power: powerPop, cal: calPop, bat: batPop, vol: volPop, bright: brPop, notif: notifPop })[name]?.toggle()
                }
            }

            CutFrame {
                id: frame
                anchors { fill: parent; leftMargin: 8; rightMargin: 8; bottomMargin: 6 }
                k: 10
                points: [[0, "k"], ["k", 0], ["40%-14", 0], ["40%", 5], ["60%", 5], ["60%+14", 0], [-0, 0], [-0, "-k"], ["-k", -0], ["-560", -0], ["-570", "-4"], [0, "-4"]]
                fill: Cyber.a(Cyber.bg, 0.82)
                stroke: Cyber.a(Cyber.cyan, 0.55)
            }
            Canvas {
                anchors { fill: parent; leftMargin: 10; rightMargin: 10; bottomMargin: 6; topMargin: 2 }
                opacity: 0.35
                onPaint: {
                    const c = getContext("2d"); c.fillStyle = "rgba(0,0,0,0.35)"
                    for (let x = 4; x < width; x += 6) { for (let y = 4; y < height; y += 6) { c.fillRect(x, y, 1, 1) } }
                }
            }

            // ================= LEFT
            Row {
                anchors { left: parent.left; verticalCenter: frame.verticalCenter; verticalCenterOffset: -2; leftMargin: 20 }
                spacing: 6
                Chip { id: powerChip; icon: "󰐥"; col: Cyber.red; onClicked: powerPop.toggle(); PowerPopup { id: powerPop; anchorItem: powerChip } }
                Chip { id: clockChip; icon: "󰃭"; label: root.clock; col: Cyber.amber; onClicked: calPop.toggle(); CalendarPopup { id: calPop; anchorItem: clockChip } }
                MeterChip { frac: st.cpu; col: Cyber.amber; icon: "󰍛"; label: "CPU"; onClicked: Quickshell.execDetached(["sh", "-c", "qs -c rippercpu"]); valText: Math.round(st.cpu * 100) + "%" }
                MeterChip { frac: st.mem; col: Cyber.cyan;  icon: "󰘚"; label: "MEM"; onClicked: Quickshell.execDetached(["sh", "-c", "qs -c rippercpu"]); valText: st.memUsedGb.toFixed(1) + "G" }
                MeterChip { frac: st.disk / 100; col: Cyber.yellow; icon: "󰋊"; label: "SSD"; onClicked: Quickshell.execDetached(["sh", "-c", "qs -c rippercpu"]); valText: st.disk + "%" }
            }

            // ================= CENTRE
            Row {
                anchors { horizontalCenter: parent.horizontalCenter; verticalCenter: frame.verticalCenter; verticalCenterOffset: 2 }
                spacing: 10
                Chip {
                    readonly property string track: root.player ? [root.player.trackTitle, root.player.trackArtist].filter(x => x).join(" – ") : ""
                    icon: root.player ? (root.player.isPlaying ? "󰓇" : "󰐊") : "󰝛"
                    label: track || (root.player ? root.player.identity : "--")
                    col: Cyber.amber; on: root.player !== null; maxWidth: 320; frame: false
                    onClicked: Quickshell.execDetached(["radioport"])
                    onRightClicked: if (root.player) root.player.togglePlaying()
                    onWheel: d => { if (root.player) d > 0 ? root.player.next() : root.player.previous() }
                }
            }

            // ================= RIGHT (CyberArch corner cluster)
            Row {
                anchors { right: parent.right; verticalCenter: frame.verticalCenter; rightMargin: 20 }
                spacing: 6
                Chip { icon: "󰖔"; label: st.nightLight ? "On" : "Off"; on: st.nightLight; col: Cyber.amber; onClicked: st.toggleNightLight() }
                Chip {
                    id: brChip
                    visible: st.brightness >= 0; icon: "󰃟"; label: st.brightness + "%"; col: Cyber.amber
                    onWheel: d => st.setBrightness(d); onClicked: brPop.toggle()
                    BrightnessPopup { id: brPop; anchorItem: brChip; stats: st }
                }
                Chip {
                    id: batChip
                    visible: st.battery >= 0
                    icon: st.charging ? "󰂄" : (st.battery > 80 ? "󰁹" : st.battery > 50 ? "󰁾" : st.battery > 20 ? "󰁻" : "󰁺")
                    label: st.battery + "%"; col: st.battery <= 20 && !st.charging ? Cyber.red : Cyber.neon
                    onClicked: batPop.toggle()
                    BatteryPopup { id: batPop; anchorItem: batChip }
                }
                Chip {
                    icon: root.muted ? "󰝟" : (root.vol > 0.5 ? "󰕾" : "󰖀"); label: Math.round(root.vol * 100) + "%"; on: !root.muted; col: root.muted ? Cyber.red : Cyber.cyan
                    id: volChip
                    onClicked: volPop.toggle()
                    onRightClicked: if (root.sink && root.sink.audio) root.sink.audio.muted = !root.sink.audio.muted
                    VolumePopup { id: volPop; anchorItem: volChip }
                    onWheel: d => root.setVol(d)
                }
                Chip {
                    id: btChip
                    icon: root.btConn.length ? "󰂱" : "󰂯"
                    label: root.btAd && root.btAd.enabled ? (root.btConn.length ? root.btConn[0].name : "Disconnected") : "Off"
                    on: root.btAd && root.btAd.enabled; col: "#4FA8FF"
                    maxWidth: 200
                    onClicked: btPop.toggle()
                    BtPopup { id: btPop; anchorItem: btChip }
                }
                Chip {
                    id: wifiChip
                    icon: root.wifiNet ? (root.wifiNet.signalStrength > 0.7 ? "󰤨" : root.wifiNet.signalStrength > 0.45 ? "󰤥" : "󰤢") : (root.wired ? "󰈀" : (Networking.wifiEnabled ? "󰤯" : "󰤮"))
                    label: root.wifiNet ? root.wifiNet.name : (root.wired ? "Wired" : (Networking.wifiEnabled ? "No link" : "Off"))
                    on: root.wired !== null || root.wifiNet !== null; col: Cyber.red
                    maxWidth: 200
                    onClicked: wifiPop.toggle()
                    WifiPopup { id: wifiPop; anchorItem: wifiChip }
                }
                Chip {
                    id: notifChip
                    icon: notifPop.dnd ? "󰂛" : (notifPop.count > 0 ? "󰂞" : "󰂚")
                    label: notifPop.count > 0 ? String(notifPop.count) : ""
                    on: notifPop.count > 0 || notifPop.dnd; col: notifPop.dnd ? Cyber.amber : Cyber.red
                    onClicked: notifPop.toggle()
                    NotifPopup { id: notifPop; anchorItem: notifChip }
                }
            }
        }
    }

    IpcHandler {
        target: "bar"
        function reload(): void { Quickshell.reload(true) }
        function popup(name: string): void { root.togglePopup(name) }
    }
}
