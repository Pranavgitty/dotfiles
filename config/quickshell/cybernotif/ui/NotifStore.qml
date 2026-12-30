import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

// The notification server plus the message stack / animation state machine
// from notifpopup.ts (intro → hold → reveal, per-frame progress, fade-out).
Item {
    id: st

    property real intro: 0
    property bool closing: false
    property real holdUntil: 0
    property bool shown: false
    property real now: Date.now()
    // "beep" strobes read Date.now() directly in the original; expose a clock
    property real clock: 0

    // rows: id, app, appRaw, desktopEntry, text, y, prog, out (0 or ms), born
    ListModel { id: msgs }
    // notification history for the MESSAGES hud: id, app, appRaw, desktopEntry, body, born, out
    ListModel { id: hist }
    readonly property ListModel history: hist
    function histIndex(id) { for (let i = 0; i < hist.count; i++) if (hist.get(i).id === id) return i; return -1 }
    function histRemove(id) { const i = histIndex(id); if (i >= 0) hist.remove(i); syncBridge() }
    function histActivate(id) {
        const i = histIndex(id); if (i < 0) return
        const h = hist.get(i), n = notifById[id]
        if (n) {
            const acts = n.actions || []; let act = null
            for (const a of acts) if (a.identifier === "default") act = a
            if (!act && acts.length) act = acts[0]
            try { if (act) act.invoke(); else n.dismiss() } catch (e) {}
        }
        focusApp(h.appRaw, h.desktopEntry)
        const pi = indexOf(id); if (pi >= 0) removeAt(pi)
    }
    function histDismiss(app) {   // app === "" → everything
        for (let i = hist.count - 1; i >= 0; i--) {
            const h = hist.get(i); if (app !== "" && h.app !== app) continue
            const n = notifById[h.id]; try { if (n) n.dismiss() } catch (e) {}
            const pi = indexOf(h.id); if (pi >= 0) removeAt(pi)
            hist.remove(i); delete notifById[h.id]
        }
        syncBridge()
    }
    readonly property ListModel model: msgs

    // ---- bridge for cyberbar: DND flag + history mirrored to a JSON file
    property bool dnd: false
    onDndChanged: syncBridge()
    readonly property string bridgePath: Quickshell.env("HOME") + "/.cache/cyberbar/notifs.json"
    function syncBridge() {
        const list = []
        for (let i = 0; i < hist.count; i++) { const h = hist.get(i); list.push({ id: h.id, app: h.app, body: h.body, born: h.born }) }
        bridge.setText(JSON.stringify({ dnd: dnd, count: hist.count, items: list }))
    }
    FileView { id: bridge; path: st.bridgePath; blockWrites: false; printErrors: false }
    Component.onCompleted: { Quickshell.execDetached(["mkdir", "-p", Quickshell.env("HOME") + "/.cache/cyberbar"]); syncTimer.start() }
    Timer { id: syncTimer; interval: 300; onTriggered: st.syncBridge() }
    readonly property int count: msgs.count
    property var notifById: ({})

    readonly property int stepY: 55

    NotificationServer {
        id: server
        actionsSupported: true
        bodySupported: true
        imageSupported: false
        persistenceSupported: false
        onNotification: n => { n.tracked = true; st.add(n) }
    }

    // ------------------------------------------------------------ add / remove
    property int fakeSeq: 900000
    function addFake(app, body) { add({ id: ++fakeSeq, appName: app, summary: "", body: body, desktopEntry: "", actions: [], dismiss: function() {}, closed: null }) }
    function add(n) {
        const appName = (n.appName || "").trim()
        const summary = (n.summary || "").trim()
        const body = (n.body || "").replace(/<[^>]+>/g, "").replace(/\s+/g, " ").trim()
        const generic = !appName || appName.toLowerCase() === "notify-send"
        const desktopEntry = (n.desktopEntry || "").trim()
        let text = body || summary || "//"
        if (text.length > 70) text = text.slice(0, 50) + " __[...]"
        const m = {
            id: n.id, app: (generic ? (summary || appName || "MESSAGE") : appName).toUpperCase().slice(0, 24),
            text: text, appRaw: appName, desktopEntry: desktopEntry,
            born: Date.now(), out: 0, prog: 0, y: -1, read: false,
        }
        notifById[n.id] = n
        hist.insert(0, { id: n.id, app: (summary || appName || "UNKNOWN").toUpperCase().slice(0, 24), appRaw: appName, desktopEntry: desktopEntry,
                         body: (body || "").slice(0, 240), born: Date.now(), out: 0 })
        while (hist.count > NTheme.historyMax) { const l = hist.get(hist.count - 1); if (indexOf(l.id) < 0) delete notifById[l.id]; hist.remove(hist.count - 1) }
        syncBridge()
        if (dnd) return
        if (msgs.count === 0) { intro = 0; closing = false; holdUntil = 0 }
        closing = false
        msgs.insert(0, m)
        while (msgs.count > NTheme.maxFrames) msgs.remove(msgs.count - 1)
        shown = true
        play()
        kick()
        lifetime.createObject(st, { id: n.id })
        if (n.closed) n.closed.connect(() => { const i = indexOf(n.id); if (i >= 0 && !msgs.get(i).read) removeAt(i) })
    }
    Component { id: lifetime; Timer { property int id: 0; interval: NTheme.lifetimeMs; running: true; onTriggered: { const i = st.indexOf(id); if (i >= 0 && !st.model.get(i).read) st.removeAt(i); destroy() } } }

    function indexOf(id) { for (let i = 0; i < msgs.count; i++) if (msgs.get(i).id === id) return i; return -1 }
    function removeAt(i) { if (i < 0 || i >= msgs.count) return; if (!msgs.get(i).out) { msgs.setProperty(i, "out", Date.now()); kick() } }

    // ------------------------------------------------------------ actions (E / X)
    function readCurrent() {
        if (msgs.count === 0) return
        const m = msgs.get(0); if (m.out) return
        msgs.setProperty(0, "read", true)
        const n = notifById[m.id]
        if (n) {
            const acts = n.actions || []
            let act = null
            for (const a of acts) if (a.identifier === "default") act = a
            if (!act && acts.length) act = acts[0]
            try { if (act) act.invoke(); else n.dismiss() } catch (e) { console.warn("[cybernotif] read:", e) }
        }
        focusApp(m.appRaw, m.desktopEntry)
        removeAt(0)
    }
    // click anywhere / IPC close: dismiss every message and fade the popup out
    function closeAll() {
        for (let i = 0; i < msgs.count; i++) {
            const m = msgs.get(i); if (m.out) continue
            msgs.setProperty(i, "read", true)
            const n = notifById[m.id]; try { if (n) n.dismiss() } catch (e) {}
            msgs.setProperty(i, "out", Date.now())
        }
        kick()
    }
    // flag file the Hyprland click bind checks so it only pays for an IPC call while we are visible
    readonly property string flag: Quickshell.env("XDG_RUNTIME_DIR") + "/cybernotif.shown"
    onShownChanged: Quickshell.execDetached(["sh", "-c", shown ? 'touch "' + flag + '"' : 'rm -f "' + flag + '"'])
    Component.onDestruction: Quickshell.execDetached(["rm", "-f", flag])

    function dismissCurrent() {
        if (msgs.count === 0) return
        const m = msgs.get(0); if (m.out) return
        msgs.setProperty(0, "read", true)
        const n = notifById[m.id]
        try { if (n) n.dismiss() } catch (e) {}
        removeAt(0)
    }

    // ------------------------------------------------------------ focusApp(): hyprctl clients match
    function norm(s) { return (s || "").toLowerCase().replace(/[^a-z0-9]/g, "") }
    property var pendingKeys: []
    function focusApp(appRaw, desktopEntry) {
        const keys = [norm(desktopEntry), norm(appRaw)].filter(k => k.length > 1)
        if (!keys.length) return
        pendingKeys = keys
        clients.running = true
    }
    Process {
        id: clients
        command: ["hyprctl", "clients", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                let list = []
                try { list = JSON.parse(text) } catch (e) { return }
                let best = null, bs = 0
                for (const c of list) {
                    if (c.mapped === false) continue
                    const cls = st.norm(c.class), icls = st.norm(c.initialClass), t = st.norm(c.title), it = st.norm(c.initialTitle)
                    for (const k of st.pendingKeys) {
                        let s = 0
                        if (cls === k || icls === k) s = 100
                        else if (cls.includes(k) || icls.includes(k) || (k.length > 3 && cls.length > 2 && k.includes(cls))) s = 60
                        else if (t.includes(k) || it.includes(k)) s = 30
                        if (s > bs) { bs = s; best = c }
                    }
                }
                if (best && best.address) Quickshell.execDetached(["hyprctl", "dispatch", 'hl.dsp.focus({ window = "address:' + best.address + '" })'])
            }
        }
    }

    // ------------------------------------------------------------ sound
    function play() {
        if (!NTheme.sound) return
        const p = Quickshell.env("HOME") + "/.config/quickshell/cybernotif/assets/audio/notif.mp3"
        const v = Math.max(0, Math.min(100, NTheme.volume))
        Quickshell.execDetached(["sh", "-c", 'mpv --no-terminal --really-quiet --volume=' + v + ' "' + p + '" 2>/dev/null || play -q -v ' + (v / 100) + ' "' + p + '" 2>/dev/null || ffplay -nodisp -autoexit -loglevel quiet -volume ' + v + ' "' + p + '" 2>/dev/null'])
    }

    // ------------------------------------------------------------ animation loop (16 ms, only while busy)
    property real lastActivity: 0
    function kick() { lastActivity = Date.now(); loop.running = true }
    Timer {
        id: loop
        interval: 16; repeat: true; running: false
        onTriggered: {
            const now = Date.now(); st.now = now; st.clock = now / 1000
            const sm = NTheme.animations
            if (!st.closing) {
                if (!sm) { st.intro = 1; st.holdUntil = now }
                else if (st.intro < 0.5) st.intro = Math.min(0.5, st.intro + 0.045)
                else if (st.holdUntil === 0) st.holdUntil = now + 700
                else if (now >= st.holdUntil && st.intro < 1) st.intro = Math.min(1, st.intro + 0.045)
            } else if (st.intro > 0) {
                st.intro = sm ? Math.max(0, st.intro - 0.05) : 0
                if (st.intro <= 0.0001) { st.intro = 0; msgs.clear(); st.closing = false; st.holdUntil = 0; st.shown = false }
            }
            let animating = false
            for (let i = 0; i < msgs.count; i++) {
                const m = msgs.get(i), target = i * st.stepY
                let y = m.y < 0 ? target : m.y
                y += (target - y) * (sm ? 0.25 : 1)
                if (Math.abs(y - m.y) > 0.01) msgs.setProperty(i, "y", y)
                if (!st.closing && st.intro > 0.7 && !m.out && m.prog < 1) msgs.setProperty(i, "prog", sm ? Math.min(1, m.prog + 0.06) : 1)
                if (m.prog < 1 || m.out || Math.abs(y - target) > 0.5) animating = true
            }
            for (let i = msgs.count - 1; i >= 0; i--) { const m = msgs.get(i); if (m.out && now - m.out > (sm ? 240 : -1)) { if (st.histIndex(m.id) < 0) delete st.notifById[m.id]; msgs.remove(i) } }
            if (msgs.count === 0 && !st.closing && st.shown) st.closing = true
            const busy = msgs.count > 0 && (st.closing || st.intro < 1 || animating)
            if (!busy && !st.closing && now - st.lastActivity > 300) loop.running = false
        }
    }
}
