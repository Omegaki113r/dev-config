pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Notification state from the swaync daemon: unread count and Do Not Disturb.
// `swaync-client -s` prints one JSON line on every change, e.g.
//   { "count": 9, "dnd": false, "visible": false, "inhibited": false }
Singleton {
    id: swaync

    property bool available: false      // false until swaync answers
    property int count: 0
    property bool dnd: false
    property bool panelVisible: false

    function togglePanel() { Quickshell.execDetached(["swaync-client", "--toggle-panel", "--skip-wait"]) }
    function toggleDnd() { Quickshell.execDetached(["swaync-client", "--toggle-dnd", "--skip-wait"]) }
    function setDnd(on) { Quickshell.execDetached(["swaync-client", on ? "--dnd-on" : "--dnd-off", "--skip-wait"]) }

    Process {
        id: subscription
        running: true
        command: ["swaync-client", "--subscribe"]
        stdout: SplitParser {
            onRead: line => {
                try {
                    var state = JSON.parse(line)
                    swaync.count = state.count
                    swaync.dnd = state.dnd
                    swaync.panelVisible = state.visible
                    swaync.available = true
                } catch (e) {}
            }
        }
        // swaync not running (or restarted): try again in a moment
        onExited: {
            swaync.available = false
            retry.start()
        }
    }

    Timer {
        id: retry
        interval: 5000
        onTriggered: subscription.running = true
    }
}
