import QtQuick

import Quickshell

import Quickshell.Hyprland

import "StatusBar"
import "Workspaces"

ShellRoot {
    id: root
    // Workspaces 1-5 live on HDMI-A-1 and 6-10 on DP-2 (see the workspace rules
    // in hypr/hyprland.lua). With DP-2 unplugged, every workspace ends up on
    // HDMI-A-1, so its bar shows all ten.
    readonly property bool dp2Connected: Quickshell.screens.some(s => s.name == "DP-2")

    StatusBar { in_screen: Quickshell.screens.find(s => s.name == "HDMI-A-1") }
    Workspaces { 
        in_screen: Quickshell.screens.find(s => s.name == "HDMI-A-1")
        in_workspaces: Hyprland.workspaces
        in_indices: root.dp2Connected ? [1, 2, 3, 4, 5] : [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
    }
    // Only create the DP-2 bar while DP-2 is connected; otherwise its screen is
    // null and the bar falls back onto HDMI-A-1 as a second bar.
    LazyLoader {
        active: root.dp2Connected
        Workspaces { 
            in_screen: Quickshell.screens.find(s => s.name == "DP-2")
            in_workspaces: Hyprland.workspaces
            in_indices: [6, 7, 8, 9, 10]
        }
    }
}
