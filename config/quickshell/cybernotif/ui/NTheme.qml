pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// CyberArch NEON palette entries used by notifpopup.ts (colors.ts defaults),
// fonts (fonts.ts) and behaviour. Override any key in ../config.json.
Singleton {
    id: root

    property color notifred:   "#FF4A44"
    property color goldd:      "#4A3D0F"   // fill of non-top frames
    property color notifgrey:  "#B2B8C0"   // small app label
    property color glyphcol:   "#AF302A"   // glyph block + CONNECTION header
    property color pure:       "#FFFFFF"
    property color notifheads: "#FFD62E"   // NEW MESSAGE
    property color notiftitle: "#FF4A44"   // app name
    property color notiffg:    "#B2B8C0"   // frame stroke + body text
    property color notifbg:    "#000000"   // top frame fill
    property color notiflbl:   "#6CE6F6"   // keycaps + READ MESSAGE / DISMISS
    // MESSAGES hud (notifmessages.ts)
    property color amber:      "#FFB224"   // hovered row
    property color white:      "#E1E8F2"
    property color msggrey:    "#78828C"   // row text / separators
    property color dimred:     "#500F0F"   // scrollbar track
    property color overlay:    "#FF2A3A"   // footer line, inactive tab, scrollbar thumb
    property color dock:       "#5EF4F8"   // detail bubbles
    property color panelbg:    "#161E2D"

    property string title:    "Quantico"
    property string mono:     "Tektur"
    property string navine:   "Rajdhani"
    property string neue:     "Orbitron"
    property string orbitron: "Orbitron"
    property string rajdhani: "Rajdhani"
    property string roboto:   "Roboto"
    property string play:     "Play"
    property string icon:     "Symbols Nerd Font"

    property int  lifetimeMs: 15000     // LIFETIME
    property int  maxFrames: 8          // MAXFR
    property int  historyMax: 500       // kept until DISMISSed in the MESSAGES hud
    property bool animations: true
    property bool sound: false
    property int  volume: 35            // 0-100, notif.mp3 playback volume
    property string monitor: ""         // "" = monitor with the cursor; else connector name

    function a(c, alpha) { return Qt.rgba(c.r, c.g, c.b, alpha) }

    FileView {
        id: cfg
        path: Quickshell.env("HOME") + "/.config/quickshell/cybernotif/config.json"
        onLoaded: {
            try {
                const o = JSON.parse(cfg.text())
                for (const k in o) if (root.hasOwnProperty(k)) root[k] = o[k]
            } catch (e) { console.warn("[cybernotif] bad config.json:", e) }
        }
    }
}
