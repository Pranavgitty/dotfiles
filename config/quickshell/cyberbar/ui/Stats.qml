import QtQuick
import Quickshell
import Quickshell.Io

// CPU / MEM / battery sampler, /proc + /sys reads on a timer (no subprocess).
Item {
    id: s
    property real cpu: 0          // 0..1
    property real mem: 0          // 0..1
    property real memUsedGb: 0
    property int battery: -1     // -1 = none
    property bool charging: false
    property int tickMs: 1500
    property int disk: 0          // % used on /
    property int brightness: -1   // %, -1 = no backlight
    property bool nightLight: false
    property string weatherTemp: ""
    property string weatherIcon: "󰖐"
    property string weatherDesc: ""
    property real lat: NaN
    property real lon: NaN

    property var _prev: null
    FileView { id: stat; path: "/proc/stat"; blockLoading: true }
    FileView { id: memi; path: "/proc/meminfo"; blockLoading: true }
    // battery probed once; files only exist on laptops
    readonly property string batDir: "/sys/class/power_supply/BAT1"
    property bool hasBat: false
    Process { id: probe; command: ["test", "-e", s.batDir + "/capacity"]; running: true; onExited: code => s.hasBat = code === 0 }
    FileView { id: batCap; path: s.hasBat ? s.batDir + "/capacity" : ""; blockLoading: true }
    FileView { id: batSt;  path: s.hasBat ? s.batDir + "/status" : ""; blockLoading: true }

    function tick() {
        stat.reload(); memi.reload(); if (hasBat) { batCap.reload(); batSt.reload() }
        const c = stat.text().split("\n")[0].trim().split(/\s+/).slice(1).map(Number)
        const idle = c[3] + c[4], total = c.reduce((a, b) => a + b, 0)
        if (_prev) { const dt = total - _prev.t, di = idle - _prev.i; if (dt > 0) cpu = 1 - di / dt }
        _prev = { t: total, i: idle }
        const kv = {}
        for (const l of memi.text().split("\n")) { const m = l.match(/^(\w+):\s+(\d+)/); if (m) kv[m[1]] = Number(m[2]) }
        if (kv.MemTotal) { const used = kv.MemTotal - (kv.MemAvailable ?? 0); mem = used / kv.MemTotal; memUsedGb = used / 1048576 }
        if (hasBat) { battery = Number(batCap.text().trim() || -1); charging = batSt.text().trim() === "Charging" }
    }
    Timer { interval: s.tickMs; running: true; repeat: true; triggeredOnStart: true; onTriggered: s.tick() }

    // ---- disk (every 60 s)
    Process { id: dfP; command: ["sh", "-c", "df --output=pcent / | tail -1"]; stdout: StdioCollector { onStreamFinished: s.disk = parseInt(text) || 0 } }
    Timer { interval: 60000; running: true; repeat: true; triggeredOnStart: true; onTriggered: dfP.running = true }

    // ---- brightness
    Process { id: brP; command: ["brightnessctl", "-m"]; stdout: StdioCollector { onStreamFinished: { const m = text.match(/(\d+)%/); s.brightness = m ? Number(m[1]) : -1 } } }
    function refreshBrightness() { brP.running = true }
    function setBrightness(delta) { Quickshell.execDetached(["sh", "-c", "brightnessctl set " + (delta > 0 ? "5%+" : "5%-") + " >/dev/null; sleep 0.1"]); brTimer.restart() }
    Timer { id: brTimer; interval: 250; onTriggered: s.refreshBrightness() }
    function setBrightnessPct(pct) { brightness = pct; Quickshell.execDetached(["brightnessctl", "-q", "set", pct + "%"]); brTimer.restart() }
    Component.onCompleted: refreshBrightness()

    // ---- night light (hyprsunset)
    Process { id: nlP; command: ["pgrep", "-x", "hyprsunset"]; onExited: code => s.nightLight = code === 0 }
    function toggleNightLight() {
        Quickshell.execDetached(["sh", "-c", nightLight ? "pkill -x hyprsunset" : "hyprsunset -t 4000 >/dev/null 2>&1 &"])
        nlTimer.restart()
    }
    Timer { id: nlTimer; interval: 400; onTriggered: nlP.running = true }
    Timer { interval: 30000; running: true; repeat: true; triggeredOnStart: true; onTriggered: nlP.running = true }

    // ---- weather: Open-Meteo, location from config lat/lon or IP geolocation
    readonly property var wmo: ({ 0: ["󰖙", "Clear"], 1: ["󰖕", "Mostly clear"], 2: ["󰖕", "Partly cloudy"], 3: ["󰖐", "Overcast"], 45: ["󰖑", "Fog"], 48: ["󰖑", "Rime fog"],
        51: ["󰖗", "Drizzle"], 53: ["󰖗", "Drizzle"], 55: ["󰖗", "Drizzle"], 61: ["󰖖", "Rain"], 63: ["󰖖", "Rain"], 65: ["󰖖", "Heavy rain"], 71: ["󰖘", "Snow"], 73: ["󰖘", "Snow"], 75: ["󰖘", "Heavy snow"],
        80: ["󰖖", "Showers"], 81: ["󰖖", "Showers"], 82: ["󰖖", "Violent showers"], 95: ["󰖓", "Thunderstorm"], 96: ["󰖓", "Thunderstorm"], 99: ["󰖓", "Thunderstorm"] })
    Process {
        id: wxP
        command: ["sh", "-c", "loc=$(curl -sf --max-time 5 https://ipinfo.io/json | grep -o '\"loc\": *\"[^\"]*' | grep -o '[0-9.-]*,[0-9.-]*'); lat=${loc%,*}; lon=${loc#*,}; [ -n \"$LAT\" ] && lat=$LAT lon=$LON; curl -sf --max-time 8 \"https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon&current=temperature_2m,weather_code\""]
        environment: ({ LAT: isNaN(s.lat) ? "" : String(s.lat), LON: isNaN(s.lon) ? "" : String(s.lon) })
        stdout: StdioCollector { onStreamFinished: {
            try { const o = JSON.parse(text).current; s.weatherTemp = Math.round(o.temperature_2m) + "°C"; const w = s.wmo[o.weather_code] || ["󰖐", "?"]; s.weatherIcon = w[0]; s.weatherDesc = w[1] }
            catch (e) { s.weatherTemp = "--" }
        } }
    }
    function wxRefresh() { wxP.running = true }
    Timer { interval: 15 * 60000; running: true; repeat: true; triggeredOnStart: true; onTriggered: wxP.running = true }
}
