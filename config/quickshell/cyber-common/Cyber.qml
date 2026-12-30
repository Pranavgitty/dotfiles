pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Shared cyberpunk palette + fonts for all `~/.config/quickshell/*` modules.
// Merged from CyberArch colors.ts (amber/cyan/red), flejz's HASS theme
// (bg/divider/darkCyan) and gwannon's Cyberpunk-2077 CSS (yellow/neon).
// Override any key in ~/.config/quickshell/cyber-common/config.json.
Singleton {
    id: root

    // ---- CyberArch core
    property color amber:   "#FFB224"
    property color cyan:    "#5EF4F8"
    property color red:     "#FF2A3A"
    property color hover:   "#55DEFF"
    property color dim:     "#9EB8BF"
    property color segOff:  "#57666B"
    property color acc:     "#C4F8FF"
    property color ink:     "#080D0F"
    // ---- flejz (HASS)
    property color bg:      "#140C15"   // dark-purple
    property color divider: "#4A1D1F"   // dark-red
    property color darkCyan:"#1D4E51"
    property color orange:  "#FFA500"
    // ---- gwannon (CSS)
    property color yellow:  "#F9F002"
    property color neon:    "#39FF14"
    property color border:  "#8AE66E"
    property color blue:    "#0C5F74"

    // ---- fonts
    property string title: "Quantico"
    property string mono:  "Tektur"
    property string body:  "Rajdhani"
    property string icon:  "Symbols Nerd Font"

    // ---- motion (gwannon --glitched-duration / --glitched-long-duration)
    property int glitchMs: 900
    property int glitchLongMs: 3000
    property bool animations: true
    property var openPopup: null        // the one Popup currently shown (closed by the click veil)

    function a(c, alpha) { return Qt.rgba(c.r, c.g, c.b, alpha) }
    function mul(c, f, alpha) { return Qt.rgba(c.r * f, c.g * f, c.b * f, alpha) }

    FileView {
        id: cfg
        path: Quickshell.env("HOME") + "/.config/quickshell/cyber-common/config.json"
        onLoaded: {
            try {
                const o = JSON.parse(cfg.text())
                for (const k in o) if (root.hasOwnProperty(k)) root[k] = o[k]
            } catch (e) { console.warn("[cyber-common] bad config.json:", e) }
        }
    }
}
