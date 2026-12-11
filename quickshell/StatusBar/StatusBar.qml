import QtQuick
import QtQuick.Effects
import QtQuick.Layouts

import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Pipewire
import Quickshell.Wayland

import "../Components"
import "../Services"
import "../Theme"

// Top bar. Left: logo, now playing. Centre: active window. Right: recording
// indicator, network speed, system stats, disk warning, notifications, audio,
// network, clock. System readings come from Services/SystemStats.qml.
PanelWindow {
    id: bar
    required property ShellScreen in_screen

    readonly property var audioSink: Pipewire.defaultAudioSink

    WlrLayershell.namespace: "status_bar_window"
    screen: in_screen
    anchors {
        left: true
        top: true
        right: true
    }
    implicitHeight: 40
    color: "transparent"

    // Don't leave popups floating when the bar hides (focus mode)
    onVisibleChanged: if (!visible) {
        volumePopup.visible = false
        systemPopup.visible = false
    }

    // Keeps the default sink bound so its volume/mute are readable and writable
    PwObjectTracker { objects: [bar.audioSink] }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    // "78°" in orange/red, only when running warm (70 °C+) to save bar space;
    // the system popup always shows the temperatures
    component Temperature: BarText {
        property int celsius: -1
        visible: celsius >= 70
        text: celsius + "°"
        color: Theme.tempColor(celsius)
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
            MediaPill { id: mediaPill }
            Separator { visible: mediaPill.visible }
        }

        // Pushes the right group to the edge. The window title is not in this
        // layout: it is centred on the whole bar (see titlePill below).
        Item { Layout.fillWidth: true }

        RowLayout {
            id: rightGroup
            spacing: 10

            // Only while an app records the microphone, screen or camera
            Separator { visible: privacyPill.visible }
            PrivacyPill { id: privacyPill }

            Separator {}
            // Network speed per second, compact ("530K", "1.2M"); the font is
            // monospaced, so fixed-length text keeps the pill's width
            Pill {
                BarText { text: Theme.icons.upload }
                BarText { text: SystemStats.formatSpeedShort(SystemStats.uploadSpeed) }
                Separator { color: Theme.accent }
                BarText { text: Theme.icons.download }
                BarText { text: SystemStats.formatSpeedShort(SystemStats.downloadSpeed) }
            }
            Separator {}
            // Memory, CPU and GPU, with temperatures. Click: system popup.
            Pill {
                id: statsPill
                interactive: true
                onClicked: systemPopup.visible = !systemPopup.visible

                BarText { text: Theme.icons.memory }
                BarText {
                    text: String(SystemStats.memUsage).padStart(3) + "%"
                    color: Theme.usageColor(SystemStats.memUsage)
                }
                Separator { color: Theme.accent }
                BarText { text: Theme.icons.cpu }
                BarText { text: String(SystemStats.cpuUsage).padStart(3) + "%" }
                Temperature { celsius: SystemStats.cpuTemp }
                Separator { color: Theme.accent; visible: SystemStats.gpuUsage >= 0 }
                BarText { text: Theme.icons.gpu; visible: SystemStats.gpuUsage >= 0 }
                BarText {
                    visible: SystemStats.gpuUsage >= 0
                    text: String(SystemStats.gpuUsage).padStart(3) + "%"
                }
                Temperature { celsius: SystemStats.gpuTemp }
            }
            // Only when / or /home is 85% full or more. Click: system popup.
            Separator { visible: diskPill.visible }
            Pill {
                id: diskPill
                visible: SystemStats.fullDisks.length > 0
                interactive: true
                onClicked: systemPopup.visible = !systemPopup.visible

                BarText { text: Theme.icons.disk; color: Theme.usageColor(SystemStats.fullDisks[0]?.percent ?? 0) }
                Repeater {
                    model: SystemStats.fullDisks
                    BarText {
                        required property var modelData
                        text: modelData.mount + " " + modelData.percent + "%"
                        color: Theme.usageColor(modelData.percent)
                    }
                }
            }
            Separator {}
            NotificationPill {}
            Separator {}
            // Default audio output. Icon shows the kind of output (or muted).
            // Left click: volume popup. Right/middle click: mute. Scroll: volume.
            Pill {
                id: audioPill
                readonly property var audio: bar.audioSink?.audio ?? null
                readonly property string sinkName: bar.audioSink?.name ?? ""
                readonly property string icon: audio?.muted ? Theme.icons.muted
                    : sinkName.startsWith("bluez") ? Theme.icons.bluetoothAudio
                    : sinkName.includes("hdmi") ? Theme.icons.hdmiAudio
                    : Theme.icons.jackAudio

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
                    text: SystemStats.netIface === "" ? Theme.icons.offline
                        : SystemStats.netWireless ? Theme.icons.wifi
                        : Theme.icons.ethernet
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
        icon: audioPill.icon
        anchorHovered: audioPill.hovered
    }

    SystemPopup {
        id: systemPopup
        anchorItem: statsPill
        anchorHovered: statsPill.hovered || diskPill.hovered
    }
}
