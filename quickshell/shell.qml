import QtQuick

import Quickshell 

import Quickshell.Hyprland

import "StatusBar"
import "Workspaces"

ShellRoot {
    StatusBar { in_screen: Quickshell.screens.find(s => s.name == "HDMI-A-1") }
    Workspaces { 
        in_screen: Quickshell.screens.find(s => s.name == "HDMI-A-1")
        in_workspaces: Hyprland.workspaces
        in_indices: [1, 2, 3, 4, 5]
    }
    // Only create the DP-2 bar while DP-2 is connected; otherwise its screen is
    // null and the bar falls back onto HDMI-A-1 as a second bar.
    LazyLoader {
        active: Quickshell.screens.some(s => s.name == "DP-2")
        Workspaces { 
            in_screen: Quickshell.screens.find(s => s.name == "DP-2")
            in_workspaces: Hyprland.workspaces
            in_indices: [6, 7, 8, 9, 10]
        }
    }
}
