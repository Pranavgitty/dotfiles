import QtQuick
import Quickshell
import "../common"

Popup {
    id: pp
    title: "SYSTEM // POWER"; col: Cyber.red
    implicitWidth: 200
    ListRow { icon: "󰌾"; text: "Lock";      col: Cyber.cyan;  onClicked: { pp.visible = false; Quickshell.execDetached(["hyprlock"]) } }
    ListRow { icon: "󰤄"; text: "Suspend";   col: Cyber.cyan;  onClicked: { pp.visible = false; Quickshell.execDetached(["systemctl", "suspend-then-hibernate"]) } }
    ListRow { icon: "󰍃"; text: "Log out";   col: Cyber.amber; onClicked: { pp.visible = false; Quickshell.execDetached(["hyprctl", "dispatch", "exit"]) } }
    ListRow { icon: "󰜉"; text: "Reboot";    col: Cyber.amber; onClicked: { pp.visible = false; Quickshell.execDetached(["systemctl", "reboot"]) } }
    ListRow { icon: "󰐥"; text: "Shut down"; col: Cyber.red;   onClicked: { pp.visible = false; Quickshell.execDetached(["systemctl", "poweroff"]) } }
}
