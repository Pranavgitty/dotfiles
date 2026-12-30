//@ pragma UseQApplication
pragma ComponentBehavior: Bound

// cybernotif — CyberArch-Shell's notification popup (notifpopup.ts) recreated
// for Quickshell. Runs as a resident `qs -c cybernotif` instance that owns
// org.freedesktop.Notifications and shows the tilted top-left HUD popup.
//   qs -c cybernotif ipc call notif read      (SUPER+ALT+E)
//   qs -c cybernotif ipc call notif dismiss   (SUPER+ALT+X)

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import "ui"

ShellRoot {
    id: root

    FontLoader { source: Qt.resolvedUrl("assets/fonts/Orbitron-Bold.ttf") }
    FontLoader { source: Qt.resolvedUrl("assets/fonts/Quantico-Bold.ttf") }
    FontLoader { source: Qt.resolvedUrl("assets/fonts/Tektur-Variable.ttf") }
    FontLoader { source: Qt.resolvedUrl("assets/fonts/Rajdhani-Bold.ttf") }
    FontLoader { source: Qt.resolvedUrl("assets/fonts/Roboto-Bold.ttf") }
    FontLoader { source: Qt.resolvedUrl("assets/fonts/Play-Regular.ttf") }

    NotifStore { id: st }

    IpcHandler {
        target: "notif"
        function read(): void { st.readCurrent() }
        function dismiss(): void { st.dismissCurrent() }
        function close(): void { st.closeAll() }
        function fake(app: string, body: string): void { st.addFake(app, body) }
        function dnd(): void { st.dnd = !st.dnd }
        function clear(): void { st.histDismiss(""); st.closeAll() }
        function activate(id: int): void { st.histActivate(id) }
        function remove(id: int): void { st.histRemove(id) }
    }
    // MESSAGES hud (history): `qs -c cybernotif ipc call hud toggle`
    IpcHandler { target: "hud"; function toggle(): void { msgHud.toggle() } function close(): void { msgHud.close() } function open(app: string): void { if (!msgHud.shown) msgHud.toggle(); msgHud.openApp(app) } function click(): void { msgHud.clickOutside() } }
    MessagesHud { id: msgHud; st: st; screen: root.targetScreen }

    // monitor with the cursor (activeMonitor() in the original), or config override
    readonly property var targetScreen: {
        if (NTheme.monitor !== "") { const s = Quickshell.screens.find(s => s.name === NTheme.monitor); if (s) return s }
        const m = Hyprland.focusedMonitor
        if (m) { const s = Quickshell.screens.find(s => s.name === m.name); if (s) return s }
        return Quickshell.screens[0]
    }

    PanelWindow {
        id: win
        screen: root.targetScreen
        visible: st.shown
        anchors { top: true; left: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "cybernotif"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        mask: Region {}          // passthrough(): clicks go to whatever is underneath

        readonly property int marginL: 16
        readonly property int marginT: 199
        implicitWidth: marginL + pop.planeW + 20
        implicitHeight: marginT + pop.planeH + 20

        Popup { id: pop; st: st; x: win.marginL; y: win.marginT }
    }
}
