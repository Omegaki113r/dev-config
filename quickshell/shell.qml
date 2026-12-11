import QtQuick

import Quickshell
import Quickshell.Io

import Quickshell.Hyprland

import "Lock"
import "Services"
import "StatusBar"
import "Workspaces"

ShellRoot {
    id: root
    // Workspaces 1-5 live on HDMI-A-1 and 6-10 on DP-2 (see the workspace rules
    // in hypr/hyprland.lua). With DP-2 unplugged, every workspace ends up on
    // HDMI-A-1, so its bar shows all ten.
    readonly property bool dp2Connected: Quickshell.screens.some(s => s.name == "DP-2")
    // Main screen; falls back to the first one if HDMI-A-1 is not connected
    readonly property var mainScreen: Quickshell.screens.find(s => s.name == "HDMI-A-1") ?? Quickshell.screens[0]

    // Focus mode: hides every bar so only the windows are left on screen (the
    // windows also take over the space the bars reserved). Toggled from
    // Hyprland with ALT+SHIFT+F, which runs `qs ipc call focus toggle`.
    property bool focusMode: false

    // Focus mode also turns on Do Not Disturb, and turns it off again afterwards
    // unless it was already on before.
    property bool dndSetByFocus: false
    onFocusModeChanged: {
        if (focusMode && !SwayNC.dnd) {
            SwayNC.setDnd(true)
            dndSetByFocus = true
        } else if (!focusMode && dndSetByFocus) {
            SwayNC.setDnd(false)
            dndSetByFocus = false
        }
    }

    IpcHandler {
        target: "focus"
        function toggle(): void { root.focusMode = !root.focusMode }
        function on(): void { root.focusMode = true }
        function off(): void { root.focusMode = false }
        function status(): bool { return root.focusMode }
    }

    // Lock screen (SUPER+L, `qs ipc call lock lock`, hypridle)
    Lock {
        mainScreen: root.mainScreen
    }

    StatusBar {
        in_screen: root.mainScreen
        visible: !root.focusMode
    }
    Workspaces {
        in_screen: root.mainScreen
        visible: !root.focusMode
        in_indices: root.dp2Connected ? [1, 2, 3, 4, 5] : [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
    }
    // Only create the DP-2 bar while DP-2 is connected; otherwise its screen is
    // null and the bar falls back onto HDMI-A-1 as a second bar.
    LazyLoader {
        active: root.dp2Connected
        Workspaces {
            in_screen: Quickshell.screens.find(s => s.name == "DP-2")
            visible: !root.focusMode
            in_indices: [6, 7, 8, 9, 10]
        }
    }
}
