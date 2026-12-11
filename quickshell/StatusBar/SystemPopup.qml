import QtQuick
import QtQuick.Layouts

import Quickshell

import "../Components"
import "../Services"
import "../Theme"

// Drop-down under the CPU/RAM pill: uptime, CPU, memory, GPU and network with
// short history graphs, and disk usage.
BarPopup {
    id: root
    cardWidth: 320

    component Header: BarText {
        color: Theme.muted
        font.pixelSize: Theme.smallFontSize
    }
    // "label ............ value" line
    component InfoLine: RowLayout {
        id: line
        property string label
        property string value
        property color valueColor: Theme.text
        Layout.fillWidth: true
        BarText { text: line.label; color: Theme.accent; Layout.fillWidth: true }
        BarText { text: line.value; color: line.valueColor }
    }

    RowLayout {
        Layout.fillWidth: true
        BarText { text: "System"; color: Theme.text; font.bold: true; Layout.fillWidth: true }
        BarText { text: "up " + SystemStats.formatUptime(SystemStats.uptimeSeconds); color: Theme.muted }
    }

    // ---- CPU ----
    InfoLine {
        label: Theme.icons.cpu + "  CPU"
        value: SystemStats.cpuUsage + "%" + (SystemStats.cpuTemp >= 0 ? "  " + SystemStats.cpuTemp + "°C" : "")
        valueColor: SystemStats.cpuTemp >= 0 ? Theme.tempColor(SystemStats.cpuTemp) : Theme.text
    }
    Sparkline {
        Layout.fillWidth: true
        values: SystemStats.cpuHistory
        maximum: 100
    }

    // ---- Memory ----
    InfoLine {
        label: Theme.icons.memory + "  Memory"
        value: SystemStats.memUsedGiB.toFixed(1) + " / " + SystemStats.memTotalGiB.toFixed(1) + " GiB"
    }
    Meter {
        Layout.fillWidth: true
        value: SystemStats.memUsage / 100
        color: Theme.usageColor(SystemStats.memUsage)
    }
    InfoLine {
        visible: SystemStats.swapTotalGiB > 0
        label: "   Swap"
        value: SystemStats.swapUsedGiB.toFixed(1) + " / " + SystemStats.swapTotalGiB.toFixed(1) + " GiB"
        valueColor: Theme.muted
    }

    // ---- GPU ----
    InfoLine {
        visible: SystemStats.gpuUsage >= 0
        label: Theme.icons.gpu + "  GPU"
        value: SystemStats.gpuUsage + "%" + (SystemStats.gpuTemp >= 0 ? "  " + SystemStats.gpuTemp + "°C" : "")
        valueColor: SystemStats.gpuTemp >= 0 ? Theme.tempColor(SystemStats.gpuTemp) : Theme.text
    }
    InfoLine {
        visible: SystemStats.vramTotalMiB > 0
        label: "   Video memory"
        value: Math.round(SystemStats.vramUsedMiB) + " / " + Math.round(SystemStats.vramTotalMiB) + " MiB"
        valueColor: Theme.muted
    }

    // ---- Network ----
    InfoLine {
        label: Theme.icons.download + "  Network" + (SystemStats.netIface ? " (" + SystemStats.netIface + ")" : "")
        value: SystemStats.netIface === "" ? "offline"
            : "↓" + SystemStats.formatSpeed(SystemStats.downloadSpeed).trim() + "  ↑" + SystemStats.formatSpeed(SystemStats.uploadSpeed).trim()
    }
    Sparkline {
        Layout.fillWidth: true
        values: SystemStats.downloadHistory
    }

    // ---- Disks ----
    Header { text: "Disks"; Layout.topMargin: 4 }
    Repeater {
        model: SystemStats.disks
        ColumnLayout {
            id: diskRow
            required property var modelData
            Layout.fillWidth: true
            spacing: 4
            InfoLine {
                label: Theme.icons.disk + "  " + diskRow.modelData.mount
                value: SystemStats.formatBytes(diskRow.modelData.used) + " / " + SystemStats.formatBytes(diskRow.modelData.size)
                    + "  " + diskRow.modelData.percent + "%"
                valueColor: Theme.usageColor(diskRow.modelData.percent) === Theme.accent ? Theme.text : Theme.usageColor(diskRow.modelData.percent)
            }
            Meter {
                Layout.fillWidth: true
                value: diskRow.modelData.percent / 100
                color: Theme.usageColor(diskRow.modelData.percent)
            }
        }
    }
}
