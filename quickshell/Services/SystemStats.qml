pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// System readings for the bar and the system popup. Read straight from /proc
// and /sys every 2 s (disks every 60 s); no shell process per sample.
Singleton {
    id: stats

    readonly property int historyLength: 60      // samples kept = 2 minutes

    // CPU
    property int cpuUsage: 0                      // %
    property int cpuTemp: -1                      // °C, -1 = no sensor
    property var cpuHistory: []                   // % per sample

    // Memory
    property int memUsage: 0                      // %
    property real memUsedGiB: 0
    property real memTotalGiB: 0
    property real swapUsedGiB: 0
    property real swapTotalGiB: 0

    // GPU (amdgpu)
    property int gpuUsage: -1                     // %, -1 = not available
    property int gpuTemp: -1                      // °C
    property real vramUsedMiB: 0
    property real vramTotalMiB: 0

    // Network (interface carrying the default route)
    property string netIface: ""
    property bool netWireless: false
    property real uploadSpeed: 0                  // MB/s
    property real downloadSpeed: 0                // MB/s
    property var downloadHistory: []              // MB/s per sample

    property real uptimeSeconds: 0

    // [{ mount, size, used, percent }] for / and /home (deduplicated)
    property var disks: []
    readonly property var fullDisks: disks.filter(d => d.percent >= 85)

    function formatSpeed(mbPerSec) {
        // Always 9 characters ("530 KB/s", "12.3 MB/s", " 117 MB/s")
        if (mbPerSec < 1) return (mbPerSec * 1024).toFixed(0).padStart(4) + " KB/s"
        if (mbPerSec < 100) return mbPerSec.toFixed(1).padStart(4) + " MB/s"
        return mbPerSec.toFixed(0).padStart(4) + " MB/s"
    }
    // Always 4 characters, for the bar ("530K", "1.2M", "117M", "1.5G").
    // Thresholds are checked on the rounded value, so 9.97 becomes " 10M", not "10.0M".
    function formatSpeedShort(mbPerSec) {
        var kb = Math.round(mbPerSec * 1024)
        if (kb < 1000) return String(kb).padStart(3) + "K"
        if (Math.round(mbPerSec * 10) < 100) return Math.max(1, mbPerSec).toFixed(1) + "M"
        if (Math.round(mbPerSec) < 1000) return String(Math.round(mbPerSec)).padStart(3) + "M"
        var gb = mbPerSec / 1024
        return (Math.round(gb * 10) < 100 ? gb.toFixed(1) : String(Math.round(gb)).padStart(3)) + "G"
    }
    function formatBytes(bytes) {
        var units = ["B", "KB", "MB", "GB", "TB"], i = 0
        while (bytes >= 1024 && i < units.length - 1) { bytes /= 1024; i++ }
        return (i >= 3 ? bytes.toFixed(1) : bytes.toFixed(0)) + " " + units[i]
    }
    function formatUptime(seconds) {
        var d = Math.floor(seconds / 86400), h = Math.floor(seconds % 86400 / 3600), m = Math.floor(seconds % 3600 / 60)
        return (d > 0 ? d + "d " : "") + (d > 0 || h > 0 ? h + "h " : "") + m + "m"
    }
    function pushHistory(list, value) {
        var next = list.concat([value])
        return next.length > historyLength ? next.slice(next.length - historyLength) : next
    }

    // ---- Sensor discovery: hwmon numbers can change between boots ----
    property string cpuTempPath: ""
    property string gpuTempPath: ""
    property string gpuBusyPath: ""
    property string vramUsedPath: ""
    property string vramTotalPath: ""

    Process {
        running: true
        command: ["sh", "-c", `
            for h in /sys/class/hwmon/hwmon*; do
                case "$(cat "$h/name")" in
                    k10temp|zenpower|coretemp) [ -z "$cpu" ] && cpu="$h/temp1_input" ;;
                    amdgpu) [ -z "$gpu" ] && gpu="$h/temp1_input" ;;
                esac
            done
            for d in /sys/class/drm/card*/device; do
                if [ -r "$d/gpu_busy_percent" ]; then busy="$d/gpu_busy_percent"; vu="$d/mem_info_vram_used"; vt="$d/mem_info_vram_total"; break; fi
            done
            echo "cpuTempPath=$cpu"; echo "gpuTempPath=$gpu"; echo "gpuBusyPath=$busy"
            echo "vramUsedPath=$vu"; echo "vramTotalPath=$vt"`]
        stdout: SplitParser {
            onRead: line => {
                var at = line.indexOf("=")
                if (at > 0) stats[line.slice(0, at)] = line.slice(at + 1)
            }
        }
    }

    // ---- Readers ----

    property var lastCpuTotal
    property var lastCpuIdle
    FileView {
        id: statFile
        path: "/proc/stat"
        onLoaded: {
            var p = text().split("\n")[0].trim().split(/\s+/)
            var idle = parseInt(p[4]) + parseInt(p[5])
            var total = p.slice(1, 8).reduce((a, b) => a + parseInt(b), 0)
            if (stats.lastCpuTotal > 0 && total > stats.lastCpuTotal) {
                stats.cpuUsage = Math.round(100 * (1 - (idle - stats.lastCpuIdle) / (total - stats.lastCpuTotal)))
                stats.cpuHistory = stats.pushHistory(stats.cpuHistory, stats.cpuUsage)
            }
            stats.lastCpuTotal = total
            stats.lastCpuIdle = idle
        }
    }

    FileView {
        id: memFile
        path: "/proc/meminfo"
        onLoaded: {
            var t = text()
            var kb = key => parseInt(t.match(new RegExp("^" + key + ":\\s+(\\d+)", "m"))?.[1] ?? "0")
            var total = kb("MemTotal"), available = kb("MemAvailable")
            if (total > 0) stats.memUsage = Math.round(100 * (total - available) / total)
            stats.memTotalGiB = total / 1048576
            stats.memUsedGiB = (total - available) / 1048576
            stats.swapTotalGiB = kb("SwapTotal") / 1048576
            stats.swapUsedGiB = (kb("SwapTotal") - kb("SwapFree")) / 1048576
        }
    }

    FileView {
        id: uptimeFile
        path: "/proc/uptime"
        onLoaded: stats.uptimeSeconds = parseFloat(text())
    }

    FileView {
        id: cpuTempFile
        path: stats.cpuTempPath
        printErrors: false
        onLoaded: stats.cpuTemp = Math.round(parseInt(text()) / 1000)
    }
    FileView {
        id: gpuTempFile
        path: stats.gpuTempPath
        printErrors: false
        onLoaded: stats.gpuTemp = Math.round(parseInt(text()) / 1000)
    }
    FileView {
        id: gpuBusyFile
        path: stats.gpuBusyPath
        printErrors: false
        onLoaded: stats.gpuUsage = parseInt(text())
    }
    FileView {
        id: vramUsedFile
        path: stats.vramUsedPath
        printErrors: false
        onLoaded: stats.vramUsedMiB = parseInt(text()) / 1048576
    }
    FileView {
        id: vramTotalFile
        path: stats.vramTotalPath
        printErrors: false
        onLoaded: stats.vramTotalMiB = parseInt(text()) / 1048576
    }

    // Default route = the line with destination 00000000; lowest metric wins.
    FileView {
        id: routeFile
        path: "/proc/net/route"
        onLoaded: {
            var best = "", bestMetric = Infinity
            for (var line of text().split("\n").slice(1)) {
                var f = line.trim().split(/\s+/)
                if (f.length > 6 && f[1] === "00000000" && parseInt(f[6]) < bestMetric) {
                    best = f[0]
                    bestMetric = parseInt(f[6])
                }
            }
            if (best !== stats.netIface) stats.lastRX = undefined   // counters restart
            stats.netIface = best
            wirelessFile.reload()
        }
    }

    // Lists wireless interfaces (absent if the machine has none)
    FileView {
        id: wirelessFile
        path: "/proc/net/wireless"
        printErrors: false
        onLoaded: stats.netWireless = stats.netIface !== ""
            && text().split("\n").some(l => l.trim().startsWith(stats.netIface + ":"))
        onLoadFailed: stats.netWireless = false
    }

    property var lastRX
    property var lastTX
    property double lastNetTime
    FileView {
        id: netDevFile
        path: "/proc/net/dev"
        onLoaded: {
            if (stats.netIface === "") {
                stats.uploadSpeed = 0
                stats.downloadSpeed = 0
                return
            }
            var line = text().split("\n").find(l => l.trim().startsWith(stats.netIface + ":"))
            if (!line) return
            var parts = line.replace(":", " ").trim().split(/\s+/)
            var rx = parseInt(parts[1]) || 0   // received bytes
            var tx = parseInt(parts[9]) || 0   // transmitted bytes
            var now = Date.now()

            if (stats.lastRX !== undefined && now > stats.lastNetTime) {
                // Divide by the real time between samples, so this is per second
                var seconds = (now - stats.lastNetTime) / 1000
                stats.downloadSpeed = Math.max(0, rx - stats.lastRX) / seconds / (1024 * 1024)
                stats.uploadSpeed   = Math.max(0, tx - stats.lastTX) / seconds / (1024 * 1024)
                stats.downloadHistory = stats.pushHistory(stats.downloadHistory, stats.downloadSpeed)
            }
            stats.lastRX = rx
            stats.lastTX = tx
            stats.lastNetTime = now
        }
    }

    // Disk usage of / and /home (one df per minute)
    Process {
        id: diskProc
        command: ["df", "-B1", "--output=source,target,size,used", "/", "/home"]
        stdout: StdioCollector {
            onStreamFinished: {
                var seen = {}, result = []
                for (var line of text.trim().split("\n").slice(1)) {
                    var f = line.trim().split(/\s+/)
                    if (f.length < 4 || seen[f[0]]) continue   // same filesystem twice
                    seen[f[0]] = true
                    var size = parseInt(f[2]), used = parseInt(f[3])
                    result.push({ mount: f[1], size: size, used: used, percent: size > 0 ? Math.round(100 * used / size) : 0 })
                }
                stats.disks = result
            }
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            statFile.reload()
            memFile.reload()
            uptimeFile.reload()
            routeFile.reload()
            netDevFile.reload()
            if (stats.cpuTempPath) cpuTempFile.reload()
            if (stats.gpuTempPath) gpuTempFile.reload()
            if (stats.gpuBusyPath) gpuBusyFile.reload()
            if (stats.vramUsedPath) vramUsedFile.reload()
            if (stats.vramTotalPath) vramTotalFile.reload()
        }
    }
    Timer {
        interval: 60000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: diskProc.running = true
    }
}
