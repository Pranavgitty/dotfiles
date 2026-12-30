import QtQuick

// SYS_INFO tab: GPU / cores / uptime tiles, CPU (and GPU) history graphs and
// the "// KEY: value" field grid.
Item {
    id: tab
    required property Backend be
    readonly property var si: be.sysInfo
    readonly property bool gpuOk: be.gpuLoad >= 0
    readonly property real sw: (width - 28) / 3
    function gb(kb) { return (kb / 1048576).toFixed(1) }
    function v(x) { return (x === undefined || x === null || x === "") ? "—" : String(x) }

    component GroupLabel: HudText { mono: true; px: 9.5; font.bold: true; col: Theme.red; alpha: 0.85 }

    GroupLabel { x: 0; y: 0; text: "// SYS_INFO" }
    Slot { x: 0; y: 14; width: tab.sw; height: 62; label: "GPU LOAD"; value: tab.gpuOk ? tab.be.gpuLoad + "%" : "N/A"; frac: tab.gpuOk ? tab.be.gpuLoad / 100 : -1; col: Theme.amber; hot: tab.gpuOk && tab.be.gpuLoad > 85 }
    Slot { x: tab.sw + 14; y: 14; width: tab.sw; height: 62; label: "CORES"; value: tab.v(tab.si.threads); frac: -1; col: Theme.cyan }
    Slot { x: (tab.sw + 14) * 2; y: 14; width: tab.sw; height: 62; label: "UPTIME"; value: tab.be.uptime; frac: -1; col: Theme.cyan }

    GroupLabel { x: 0; y: 94; text: "// CPU" }
    Graph { x: 0; y: 104; width: parent.width; height: 38; data: tab.be.cpuHist; maxV: 100; col: Theme.amber }
    GroupLabel { visible: tab.gpuOk; x: 0; y: 156; text: "// GPU" }
    Graph { visible: tab.gpuOk; x: 0; y: 166; width: parent.width; height: 38; data: tab.be.gpuHist; maxV: 100; col: Theme.cyan }

    readonly property real gy: tab.gpuOk ? 218 : 156
    readonly property var fields: [
        ["MACHINE_NAME", si.host], ["ACTIVE_USER", si.user], ["OS", si.distro],
        ["KERNEL", si.kernel], ["ARCH", si.arch], ["CORE_CPU", si.coresPhys],
        ["THREADS", si.threads], ["CPU_MODEL", si.cpu], ["CPU_FREQ", si.maxFreq],
        ["CPU_CACHE", si.cache], ["GPU_MODEL", si.gpu], ["GPU_DRIVER", si.gpuDriver],
        ["GPU_VRAM", si.gpuVram], ["GPU_TEMP", be.gpuTemp],
        ["MEMORY", gb(be.memU) + "/" + gb(be.memT) + "G"],
        ["SWAP", be.swapT ? gb(be.swapU) + "/" + gb(be.swapT) + "G" : "—"],
        ["DISK", be.disks[0] ? be.disks[0].used.toFixed(0) + "/" + be.disks[0].size.toFixed(0) + "G" : "—"],
        ["BATTERY", si.battery], ["WM", si.wm], ["SESSION", si.session],
        ["SHELL", si.shell], ["TERMINAL", si.term], ["RESOLUTION", tab.Window.width + "x" + tab.Window.height],
        ["PACKAGES", si.pkgs], ["PROCESSES", be.procCount], ["LOAD_AVG", be.load], ["LOCAL_IP", si.localIp],
    ]
    Grid {
        x: 0; y: tab.gy; columns: 3; columnSpacing: 0; rowSpacing: 0
        Repeater {
            model: tab.fields
            Row {
                required property var modelData
                width: tab.width / 3; height: 30
                HudText { text: "// " + modelData[0] + ": "; mono: true; px: 10.5; col: Theme.red; alpha: 0.85; y: 10 }
                HudText { text: tab.v(modelData[1]); px: 11.5; col: Theme.cyan; alpha: 0.95; y: 9; width: tab.width / 3 - 140; elide: Text.ElideRight }
            }
        }
    }
}
