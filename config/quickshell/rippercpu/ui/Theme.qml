pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Palette + fonts of CyberArch's default theme (colors.ts), as used by the
// SYSTEM MONITOR modal. Override any key in ../config.json.
Singleton {
    id: root

    // ---- colors (CyberArch names: amber / dock / overlay / sysveil / glassacc / modalhov)
    property color amber:   "#FFB224"   // SYSY  – CPU side
    property color cyan:    "#5EF4F8"   // SYSC  – MEM side, frames, process rows
    property color red:     "#FF2A3A"   // SYSR  – labels, kill button, tabs
    property color veil:    "#FF2A3A"   // sysveil – radial background tint
    property color acc:     "#C4F8FF"   // glassacc – process CPU column
    property color hover:   "#55DEFF"   // modalhov – hovered buttons
    property color dim:     "#9EB8BF"   // SYSDIM
    property color segOff:  "#57666B"   // SEGOFF – unlit ladder segments
    property color selRow:  "#FF6670"   // selected process row (1, .4, .44)
    property color ink:     "#080D0F"   // text on solid chips

    // ---- fonts
    property string title: "Quantico"
    property string mono:  "Tektur"
    property string icon:  "Symbols Nerd Font"

    // ---- behaviour
    property int  tickMs: 900          // original pollMs
    property int  topN: 20             // original: head -20
    property bool animations: true
    property bool confirmKill: true    // two-step FORCE KILL (safety addition)

    function a(c, alpha) { return Qt.rgba(c.r, c.g, c.b, alpha) }
    function mul(c, f, alpha) { return Qt.rgba(c.r * f, c.g * f, c.b * f, alpha) }

    FileView {
        id: cfg
        path: Quickshell.env("HOME") + "/.config/quickshell/rippercpu/config.json"
        onLoaded: {
            try {
                const o = JSON.parse(cfg.text())
                for (const k in o) if (root.hasOwnProperty(k)) root[k] = o[k]
            } catch (e) { console.warn("[rippercpu] bad config.json:", e) }
        }
    }
}
