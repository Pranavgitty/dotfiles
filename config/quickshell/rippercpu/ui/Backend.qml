import QtQuick
import Quickshell
import Quickshell.Io

// Owns the single procd.py sampler process and mirrors its JSON ticks
// into plain properties the views bind to.
Item {
    id: be

    property string root: Quickshell.env("HOME") + "/.config/quickshell/rippercpu"

    // live sample
    property int cpu: 0
    property var cores: []
    property real memU: 0
    property real memT: 1
    property real memCache: 0
    property real swapU: 0
    property real swapT: 0
    property string up: "0.0"
    property string down: "0.0"
    property var upHist: []
    property var downHist: []
    property var cpuHist: []
    property var gpuHist: []
    property int temp: 0
    property int mhz: 0
    property string load: "—"
    property string uptime: "—"
    property var disks: []
    property var procs: []
    property var selProc: null
    property int procCount: 0
    property int gpuLoad: -1
    property string gpuTemp: "—"
    property var sysInfo: ({})
    property var logLines: []
    property bool ready: false

    // selection / kill flow
    property int selected: 0
    property bool armed: false
    property string notice: ""

    signal ticked()

    function select(pid) {
        selected = pid; armed = false
        console.info("[rippercpu] select", pid)
        if (pid > 0) proc.write("select " + pid + "\n")
    }
    function clearSelection() { selected = 0; selProc = null; armed = false }

    // FORCE KILL: first press arms, second press (within 4 s) fires SIGKILL.
    function requestKill() {
        if (selected <= 0) return
        if (Theme.confirmKill && !armed) { armed = true; armTimer.restart(); console.info("[rippercpu] armed kill", selected); return }
        console.info("[rippercpu] SIGKILL", selected)
        armed = false
        proc.write("kill " + selected + "\n")
    }
    function fetchLogs() { proc.write("logs\n") }

    Timer { id: armTimer; interval: 4000; onTriggered: be.armed = false }
    Timer { id: noticeTimer; interval: 3000; onTriggered: be.notice = "" }
    function say(s) { notice = s; noticeTimer.restart() }

    function pushHist(arr, v, max) {
        const a = arr.slice(); a.push(v); if (a.length > max) a.shift(); return a
    }

    Process {
        id: proc
        command: ["python3", be.root + "/backend/procd.py", String(Theme.tickMs), String(Theme.topN)]
        running: true
        stdinEnabled: true
        stdout: SplitParser {
            onRead: line => {
                let o
                try { o = JSON.parse(line) } catch (e) { return }
                if (o.type === "tick") {
                    be.cpu = o.cpu; be.cores = o.cores
                    be.memU = o.memU; be.memT = o.memT; be.memCache = o.memCache
                    be.swapU = o.swapU; be.swapT = o.swapT
                    be.up = o.up; be.down = o.down
                    be.upHist = be.pushHist(be.upHist, o.upMbps, 40)
                    be.downHist = be.pushHist(be.downHist, o.downMbps, 40)
                    be.cpuHist = be.pushHist(be.cpuHist, o.cpu, 60)
                    be.temp = o.temp; be.mhz = o.mhz; be.load = o.load; be.uptime = o.uptime
                    be.disks = o.disks; be.procs = o.procs; be.procCount = o.procCount
                    if (o.gpu !== null && o.gpu !== undefined) {
                        const g = (typeof o.gpu === "object") ? o.gpu.load : o.gpu
                        if (typeof o.gpu === "object") be.gpuTemp = o.gpu.temp
                        be.gpuLoad = g
                        if (g >= 0) be.gpuHist = be.pushHist(be.gpuHist, g, 40)
                    }
                    if (be.selected > 0) {
                        if (o.sel) be.selProc = o.sel
                        else { be.say("PID " + be.selected + " GONE"); be.clearSelection() }
                    }
                    be.ready = true
                    be.ticked()
                } else if (o.type === "sysinfo") {
                    be.sysInfo = o
                } else if (o.type === "logs") {
                    be.logLines = o.lines
                } else if (o.type === "killed") {
                    console.info("[rippercpu] kill result", JSON.stringify(o))
                    be.say(o.ok ? "KILLED PID " + o.pid : "KILL FAILED :: " + o.err)
                    if (o.ok) be.clearSelection()
                }
            }
        }
        stderr: SplitParser { onRead: line => console.warn("[procd]", line) }
        onExited: (code, status) => { if (code !== 0) console.warn("[rippercpu] procd exited", code) }
    }

    Component.onDestruction: { try { proc.write("quit\n") } catch (e) {} }
}
