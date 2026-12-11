import QtQuick
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects

import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

import "../Pill"

PanelWindow {
    id: bar
    property int cpu_usage
    property var last_cpu_total
    property var last_cpu_idle
    property int mem_usage
    property var lastRX
    property var lastTX
    property double lastNetTime
    property double upload_speed
    property double download_speed
    required property ShellScreen in_screen
    screen: in_screen
    anchors {
        left: true
        top: true
        right: true
        bottom: false
    }
    implicitHeight: 40
    color: "transparent"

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

            Rectangle {
                Layout.preferredWidth: 100
                Layout.preferredHeight: 30
                radius: 15
                color: "#282828"

                Rectangle {
                    width: 25
                    height: 25
                    anchors { centerIn: parent }
                    color: "#00000000"

                    Image {
                        id: image_omega_logo
                        source: "assets/images/title_logo.png"
                        mipmap: true
                        fillMode: Image.PreserveAspectFit
                        sourceSize.height: parent.height
                        visible: false
                        smooth: false
                        anchors { centerIn: parent }
                    }
                    OpacityMask {
                        anchors { fill: image_omega_logo }
                        source: image_omega_logo
                        maskSource: Rectangle {
                            width: image_omega_logo.width
                            height: image_omega_logo.height
                            radius: width / 2
                        }
                    }
                }
            }
            Rectangle { implicitWidth: 1; implicitHeight: 16; color: "#AAAAAA" }
        }

        // Pushes the right group to the edge. The window title is not in this
        // layout: it is centred on the whole bar (see titlePill below).
        Item { Layout.fillWidth: true }

        RowLayout {
            id: rightGroup
            spacing: 10

            Rectangle { implicitWidth: 1; implicitHeight: 16; color: "#AAAAAA" }
            Rectangle {
                Layout.preferredWidth: 175
                Layout.preferredHeight: 30
                radius: 15
                color: "#282828"

                RowLayout {
                    anchors {
                        fill: parent
                        leftMargin: 10
                        rightMargin: 10
                        topMargin: 5
                        bottomMargin: 5
                    }
                    spacing: 10

                    Text {
                        text: ""
                        font { pixelSize: 10; weight: Font.Thin }
                        color: "#d79921"
                    }
                    Text {
                        text: bar.upload_speed.toFixed(2) + " MB/s"
                        font { pixelSize: 10; weight: Font.Thin }
                        color: "#d79921"
                    }
                    Rectangle { implicitWidth: 1; implicitHeight: 16; color: "#d79921" }
                    Text {
                        text: ""
                        font { pixelSize: 10; weight: Font.Thin }
                        color: "#d79921"
                    }
                    Text {
                        text: bar.download_speed.toFixed(2) + " MB/s"
                        font { pixelSize: 10; weight: Font.Thin }
                        color: "#d79921"
                    }
                }
            }
            Rectangle { implicitWidth: 1; implicitHeight: 16; color: "#AAAAAA" }
            Rectangle {
                Layout.preferredWidth: 150
                Layout.preferredHeight: 30
                radius: 15
                color: "#282828"

                RowLayout {
                    anchors {
                        fill: parent
                        leftMargin: 10
                        rightMargin: 10
                        topMargin: 5
                        bottomMargin: 5
                    }
                    spacing: 10

                    Text {
                        text: ""
                        Layout.fillWidth: true
                        Layout.horizontalStretchFactor: 1
                        color: "#d79921"
                    }

                    Text {
                        text: bar.mem_usage + "%"
                        Layout.fillWidth: true
                        Layout.horizontalStretchFactor: 1
                        color: "#d79921"
                    }

                    Rectangle { implicitWidth: 1; implicitHeight: 16; color: "#d79921" }

                    Text {
                        text: ""
                        Layout.fillWidth: true
                        Layout.horizontalStretchFactor: 1
                        color: "#d79921"
                    }

                    Text {
                        text: bar.cpu_usage + "%"
                        Layout.fillWidth: true
                        Layout.horizontalStretchFactor: 1
                        color: "#d79921"
                    }
                }
            }
            Rectangle { implicitWidth: 1; implicitHeight: 16; color: "#AAAAAA" }
            Pill {
                in_width: 30
                in_height: 30

                in_border_radius: 20

                Text {
                    anchors { centerIn: parent }
                    text: "󱀞"
                    color: "#d79921"
                }
            }
//        Rectangle {
//            width: 30
//            height: 30
//            topLeftRadius: 20
//            topRightRadius: 20
//            bottomRightRadius: 20
//            bottomLeftRadius: 20
//            color: "#282828"
//
//            Text {
//                anchors { centerIn: parent }
//                text: "\udb86\udc6c"
//                color: "#d79921"
//            } 
//        }
//        Rectangle {
//            width: 30
//            height: 30
//            topLeftRadius: 20
//            topRightRadius: 20
//            bottomRightRadius: 20
//            bottomLeftRadius: 20
//            color: "#282828"
//
//            Text {
//                anchors { centerIn: parent }
//                text: "\udb82\udd70"
//                color: "#d79921"
//            } 
//        }
            Rectangle { implicitWidth: 1; implicitHeight: 16; color: "#AAAAAA" }
//        Rectangle {
//                width: 30
//                height: 30
//                topLeftRadius: 20
//                topRightRadius: 20
//                bottomRightRadius: 20
//                bottomLeftRadius: 20
//                color: "#282828"
//
//                Text {
//                    anchors { centerIn: parent }
//                    text: "\udb82\udfe1"
//                    color: "#d79921"
//                } 
//            }
//            Rectangle {
//                width: 30
//                height: 30
//                topLeftRadius: 20
//                topRightRadius: 20
//                bottomRightRadius: 20
//                bottomLeftRadius: 20
//                color: "#282828"
//
//                Text {
//                    anchors { centerIn: parent }
//                    text: "\udb80\udc02"
//                    color: "#d79921"
//                } 
//            }
//            Rectangle {
//                width: 30
//                height: 30
//                topLeftRadius: 20
//                topRightRadius: 20
//                bottomRightRadius: 20
//                bottomLeftRadius: 20
//                color: "#282828"
//
//                Text {
//                    anchors { centerIn: parent }
//                    text: "\udb85\udeb5"
//                    color: "#d79921"
//                } 
//            }
//            Rectangle {
//                width: 30
//                height: 30
//                topLeftRadius: 20
//                topRightRadius: 20
//                bottomRightRadius: 20
//                bottomLeftRadius: 20
//                color: "#282828"
//
//                Text {
//                    anchors { centerIn: parent }
//                    text: "\udb85\udebc"
//                    color: "#d79921"
//                } 
//            }
//            Rectangle {
//                width: 30
//                height: 30
//                topLeftRadius: 20
//                topRightRadius: 20
//                bottomRightRadius: 20
//                bottomLeftRadius: 20
//                color: "#282828"
//
//                Text {
//                    anchors { centerIn: parent }
//                    text: "\udb81\udda9"
//                    color: "#d79921"
//                } 
//            }
//            Rectangle {
//                width: 30
//                height: 30
//                topLeftRadius: 20
//                topRightRadius: 20
//                bottomRightRadius: 20
//                bottomLeftRadius: 20
//                color: "#282828"
//
//                Text {
//                    anchors { centerIn: parent }
//                    text: "\udb80\ude02"
//                    color: "#d79921"
//                } 
//            }
            Rectangle {
                Layout.preferredWidth: 30
                Layout.preferredHeight: 30
                radius: 15
                color: "#282828"

                Text {
                    anchors { centerIn: parent }
                    text: "󰈁"
                    color: "#d79921"
                }
            }
            Rectangle { implicitWidth: 1; implicitHeight: 16; color: "#AAAAAA" }
            Rectangle {
                Layout.preferredWidth: 100
                Layout.preferredHeight: 30
                radius: 15
                color: "#282828"

                Text {
                    id: text_clock
                    anchors { centerIn: parent }
                    // hh = 12-hour clock, to go with AM/PM ("HH" is 24-hour)
                    text: Qt.formatTime(new Date(), "hh:mm AP")
                    color: "#d79921"

                    Timer {
                        interval: 1000
                        running: true
                        repeat: true
                        onTriggered: text_clock.text = Qt.formatTime(new Date(), "hh:mm AP")
                    }
                }
            }
        }
    }

    // Active window title, centred on the bar rather than between the left and
    // right groups (which differ in width). It sizes to the text, never grows
    // into either group, elides long titles and hides when nothing is focused.
    Pill {
        id: titlePill
        readonly property string title: Hyprland.activeToplevel?.title ?? ""
        readonly property int sideWidth: Math.max(leftGroup.implicitWidth, rightGroup.implicitWidth) + 20
        readonly property int maxWidth: Math.max(0, bar.width - 2 * (sideWidth + 10))

        // Round the text width UP: in_width is an int, and rounding down left the
        // text a fraction of a pixel too narrow, so every title got elided.
        // (implicitWidth is always the full, unelided title width.)
        in_width: Math.min(Math.ceil(titleText.implicitWidth) + 30, maxWidth)
        in_height: 30
        in_border_radius: 20
        anchors { centerIn: parent }
        visible: title !== "" && maxWidth > 40

        Text {
            id: titleText
            text: titlePill.title
            width: titlePill.width - 30
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            anchors { centerIn: parent }
            color: "#FFFFFF"
        }
    }

    Process {
        id: cpuProc
        command: ["sh", "-c", "head -1 /proc/stat"]
        stdout: SplitParser {
            onRead: data => {
                if (!data) return
                var p = data.trim().split(/\s+/)
                var idle = parseInt(p[4]) + parseInt(p[5])
                var total = p.slice(1, 8).reduce((a, b) => a + parseInt(b), 0)
                if (last_cpu_total > 0) {
                    cpu_usage = Math.round(100 * (1 - (idle - last_cpu_idle) / (total - last_cpu_total)))
                }
                last_cpu_total = total
                last_cpu_idle = idle
            }
        }
        Component.onCompleted: running = true
    }
    Process {
        id: memProc
        command: ["sh", "-c", "free | grep Mem"]
        stdout: SplitParser {
            onRead: data => {
                if (!data) return
                var parts = data.trim().split(/\s+/)
                var total = parseInt(parts[1]) || 1
                var used = parseInt(parts[2]) || 0
                mem_usage = Math.round(100 * used / total)
            }
        }
        Component.onCompleted: running = true
    }
    Process {
        id: netProc
        // Counters of whichever interface carries the default route, so this
        // keeps working when the NIC name changes (it was hardcoded to enp5s0).
        command: ["sh", "-c", "iface=$(ip route show default | awk '{print $5; exit}'); [ -n \"$iface\" ] && grep \"^ *$iface:\" /proc/net/dev"]
        stdout: SplitParser {
            onRead: data => {
                if (!data) return

                var parts = data.replace(":", " ").trim().split(/\s+/)

                var rx = parseInt(parts[1]) || 0   // received bytes
                var tx = parseInt(parts[9]) || 0   // transmitted bytes
                var now = Date.now()

                if (lastRX !== undefined && now > lastNetTime) {
                    // Divide by the real time between samples, so this is per second
                    var seconds = (now - lastNetTime) / 1000
                    download_speed = Math.max(0, rx - lastRX) / seconds / (1024 * 1024)
                    upload_speed   = Math.max(0, tx - lastTX) / seconds / (1024 * 1024)
                }

                lastRX = rx
                lastTX = tx
                lastNetTime = now
            }
        }
        Component.onCompleted: running = true
    }
    Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: {
            cpuProc.running = true
            memProc.running = true
            netProc.running = true
        }
    }
}
