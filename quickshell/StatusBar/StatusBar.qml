import QtQuick
import QtQuick.Effects
import QtQuick.Layouts

import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Services.Pipewire
import Quickshell.Wayland

import "../Components"
import "../Theme"

PanelWindow {
    id: bar
    required property ShellScreen in_screen

    // Stats, refreshed every 2 s from /proc by the FileViews at the bottom
    property int cpu_usage
    property var last_cpu_total
    property var last_cpu_idle
    property int mem_usage
    property string net_iface: ""      // interface carrying the default route
    property bool net_wireless: false
    property var lastRX
    property var lastTX
    property double lastNetTime
    property double upload_speed       // MB/s
    property double download_speed     // MB/s

    readonly property var audioSink: Pipewire.defaultAudioSink

    // Always 9 characters ("530 KB/s", "12.3 MB/s", " 117 MB/s") so the pill keeps its width
    function formatSpeed(mbPerSec) {
        if (mbPerSec < 1) return (mbPerSec * 1024).toFixed(0).padStart(4) + " KB/s"
        if (mbPerSec < 100) return mbPerSec.toFixed(1).padStart(4) + " MB/s"
        return mbPerSec.toFixed(0).padStart(4) + " MB/s"
    }

    // Nerd Font glyphs, named as in the font
    readonly property var icons: ({
        upload: "",                       // fa-upload
        download: "",                     // fa-download
        memory: "",                       // fae-chip
        cpu: "",                          // oct-cpu
        hdmiAudio: "\u{F101E}",                 // md-cast_audio
        jackAudio: "\u{F186C}",                 // md-audio_input_stereo_minijack
        bluetoothAudio: "\u{F0970}",            // md-headphones_bluetooth
        muted: "\u{F0581}",                     // md-volume_off
        ethernet: "\u{F0201}",                  // md-ethernet_cable
        wifi: "\u{F05A9}",                      // md-wifi
        offline: "\u{F0202}",                   // md-ethernet_cable_off
    })

    WlrLayershell.namespace: "status_bar_window"
    screen: in_screen
    anchors {
        left: true
        top: true
        right: true
    }
    implicitHeight: 40
    color: "transparent"

    // Don't leave the volume popup floating when the bar hides (focus mode)
    onVisibleChanged: if (!visible) volumePopup.visible = false

    // Keeps the default sink bound so its volume/mute are readable and writable
    PwObjectTracker { objects: [bar.audioSink] }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    RowLayout {
        anchors {
            fill: parent
            leftMargin: 10
            rightMargin: 10
            topMargin: 5
            bottomMargin: 5
        }
        spacing: 10

        RowLayout {
            id: leftGroup
            spacing: 10

            Pill {
                implicitWidth: 100

                // Logo, masked to a circle
                Item {
                    Layout.preferredWidth: 25
                    Layout.preferredHeight: 25

                    Image {
                        id: logo
                        anchors.fill: parent
                        source: "assets/images/title_logo.png"
                        sourceSize: Qt.size(50, 50)
                        fillMode: Image.PreserveAspectCrop
                        smooth: true
                        visible: false
                    }
                    MultiEffect {
                        anchors.fill: logo
                        source: logo
                        maskEnabled: true
                        maskSource: logoMask
                        maskThresholdMin: 0.5
                        maskSpreadAtMin: 1.0
                    }
                    Item {
                        id: logoMask
                        anchors.fill: parent
                        layer.enabled: true
                        visible: false
                        Rectangle {
                            anchors.fill: parent
                            radius: width / 2
                            color: "black"
                        }
                    }
                }
            }
            Separator {}
        }

        // Pushes the right group to the edge. The window title is not in this
        // layout: it is centred on the whole bar (see titlePill below).
        Item { Layout.fillWidth: true }

        RowLayout {
            id: rightGroup
            spacing: 10

            Separator {}
            // Network speed (the font is monospaced, so fixed-length text = fixed width)
            Pill {
                BarText { text: bar.icons.upload }
                BarText { text: bar.formatSpeed(bar.upload_speed) }
                Separator { color: Theme.accent }
                BarText { text: bar.icons.download }
                BarText { text: bar.formatSpeed(bar.download_speed) }
            }
            Separator {}
            Pill {
                BarText { text: bar.icons.memory }
                BarText { text: String(bar.mem_usage).padStart(3) + "%" }
                Separator { color: Theme.accent }
                BarText { text: bar.icons.cpu }
                BarText { text: String(bar.cpu_usage).padStart(3) + "%" }
            }
            Separator {}
            // Default audio output. Icon shows the kind of output (or muted).
            // Left click: volume slider popup. Right/middle click: mute. Scroll: volume.
            Pill {
                id: audioPill
                readonly property var audio: bar.audioSink?.audio ?? null
                readonly property string sinkName: bar.audioSink?.name ?? ""
                readonly property string icon: audio?.muted ? bar.icons.muted
                    : sinkName.startsWith("bluez") ? bar.icons.bluetoothAudio
                    : sinkName.includes("hdmi") ? bar.icons.hdmiAudio
                    : bar.icons.jackAudio

                interactive: audio !== null
                onClicked: mouse => {
                    if (mouse.button === Qt.LeftButton) volumePopup.visible = !volumePopup.visible
                    else audio.muted = !audio.muted
                }
                onWheel: wheel => {
                    var step = wheel.angleDelta.y > 0 ? 0.05 : -0.05
                    audio.volume = Math.max(0, Math.min(1, audio.volume + step))
                }

                BarText { text: audioPill.icon }
                BarText {
                    visible: audioPill.audio !== null
                    text: String(Math.round((audioPill.audio?.volume ?? 0) * 100)).padStart(3) + "%"
                }
            }
            Separator {}
            // Network connection: wired, wireless or offline. Click: open nmtui.
            Pill {
                interactive: true
                onClicked: Quickshell.execDetached(["kitty", "-e", "nmtui"])

                BarText {
                    text: bar.net_iface === "" ? bar.icons.offline
                        : bar.net_wireless ? bar.icons.wifi
                        : bar.icons.ethernet
                }
            }
            Separator {}
            Pill {
                implicitWidth: 100
                // hh = 12-hour clock, to go with AM/PM ("HH" is 24-hour)
                BarText { text: Qt.formatTime(clock.date, "hh:mm AP") }
            }
        }
    }

    // Active window: application name (gold) followed by the window title, e.g.
    // "kitty  ~". Centred on the bar rather than between the left and right
    // groups (which differ in width). It sizes to the text, never grows into
    // either group, elides long titles and hides when nothing is focused.
    Pill {
        id: titlePill
        readonly property var toplevel: Hyprland.activeToplevel
        readonly property string appId: toplevel?.wayland?.appId ?? ""
        // Display name from the app's .desktop file ("org.kde.dolphin" -> "Dolphin"),
        // falling back to the raw app id. Reading applications.values starts the
        // (async) scan of .desktop files and re-evaluates this when it finishes.
        readonly property string appName: appId === "" ? ""
            : DesktopEntries.applications.values.length >= 0
              ? (DesktopEntries.heuristicLookup(appId)?.name || appId) : appId
        readonly property string rawTitle: toplevel?.title ?? ""
        // Skip the title when it only repeats the app name
        readonly property string title: rawTitle.toLowerCase() === appName.toLowerCase() ? "" : rawTitle
        readonly property int sideWidth: Math.max(leftGroup.implicitWidth, rightGroup.implicitWidth) + 20
        readonly property int maxWidth: Math.max(0, bar.width - 2 * (sideWidth + 10))
        readonly property int gap: appName !== "" && title !== "" ? spacing : 0

        // Round text widths UP: the width is an int, and rounding down left the
        // text a fraction of a pixel too narrow, so every title got elided.
        // (implicitWidth is always the full, unelided text width.)
        implicitWidth: Math.min(Math.ceil(appText.implicitWidth) + gap
                                + Math.ceil(titleText.implicitWidth) + 2 * padding, maxWidth)
        anchors.centerIn: parent
        visible: (appName !== "" || title !== "") && maxWidth > 40

        BarText {
            id: appText
            visible: titlePill.appName !== ""
            text: titlePill.appName
            font.bold: true
        }
        BarText {
            id: titleText
            visible: titlePill.title !== ""
            // Whatever the app name leaves; only the title is elided
            Layout.preferredWidth: Math.max(0, titlePill.width - 2 * titlePill.padding
                                               - Math.ceil(appText.implicitWidth) - titlePill.gap)
            text: titlePill.title
            color: Theme.text
            elide: Text.ElideRight
        }
    }

    VolumePopup {
        id: volumePopup
        anchorItem: audioPill
        sink: bar.audioSink
        icon: audioPill.icon
    }

    // Close the popup when clicking anywhere outside it. The bar is included so
    // a click on the audio pill toggles the popup instead of closing+reopening.
    HyprlandFocusGrab {
        windows: [volumePopup, bar]
        active: volumePopup.visible
        onCleared: volumePopup.visible = false
    }

    // ---- Stats: read /proc directly every 2 s (no shell processes) ----

    FileView {
        id: statFile
        path: "/proc/stat"
        onLoaded: {
            var p = text().split("\n")[0].trim().split(/\s+/)
            var idle = parseInt(p[4]) + parseInt(p[5])
            var total = p.slice(1, 8).reduce((a, b) => a + parseInt(b), 0)
            if (bar.last_cpu_total > 0 && total > bar.last_cpu_total) {
                bar.cpu_usage = Math.round(100 * (1 - (idle - bar.last_cpu_idle) / (total - bar.last_cpu_total)))
            }
            bar.last_cpu_total = total
            bar.last_cpu_idle = idle
        }
    }

    FileView {
        id: memFile
        path: "/proc/meminfo"
        onLoaded: {
            var total = parseInt(text().match(/^MemTotal:\s+(\d+)/m)?.[1] ?? "0")
            var available = parseInt(text().match(/^MemAvailable:\s+(\d+)/m)?.[1] ?? "0")
            if (total > 0) bar.mem_usage = Math.round(100 * (total - available) / total)
        }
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
            if (best !== bar.net_iface) bar.lastRX = undefined   // counters restart
            bar.net_iface = best
            wirelessFile.reload()
        }
    }

    // Lists wireless interfaces (absent if the machine has none)
    FileView {
        id: wirelessFile
        path: "/proc/net/wireless"
        printErrors: false
        onLoaded: bar.net_wireless = bar.net_iface !== ""
            && text().split("\n").some(l => l.trim().startsWith(bar.net_iface + ":"))
        onLoadFailed: bar.net_wireless = false
    }

    FileView {
        id: netDevFile
        path: "/proc/net/dev"
        onLoaded: {
            if (bar.net_iface === "") {
                bar.upload_speed = 0
                bar.download_speed = 0
                return
            }
            var line = text().split("\n").find(l => l.trim().startsWith(bar.net_iface + ":"))
            if (!line) return
            var parts = line.replace(":", " ").trim().split(/\s+/)
            var rx = parseInt(parts[1]) || 0   // received bytes
            var tx = parseInt(parts[9]) || 0   // transmitted bytes
            var now = Date.now()

            if (bar.lastRX !== undefined && now > bar.lastNetTime) {
                // Divide by the real time between samples, so this is per second
                var seconds = (now - bar.lastNetTime) / 1000
                bar.download_speed = Math.max(0, rx - bar.lastRX) / seconds / (1024 * 1024)
                bar.upload_speed   = Math.max(0, tx - bar.lastTX) / seconds / (1024 * 1024)
            }
            bar.lastRX = rx
            bar.lastTX = tx
            bar.lastNetTime = now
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
            routeFile.reload()
            netDevFile.reload()
        }
    }
}
