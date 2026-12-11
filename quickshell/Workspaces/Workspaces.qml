import QtQuick
import QtQuick.Layouts

import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

import "../Components"
import "../Theme"

PanelWindow {
    id: root
    required property ShellScreen in_screen
    required property var in_indices

    // The Hyprland monitor this bar sits on, so "active" means the workspace
    // shown on THIS monitor, not whichever monitor has focus.
    readonly property var monitor: Hyprland.monitorFor(in_screen)

    // Workspaces above 10 only exist while a fullscreen app needs one (see
    // FULLSCREEN WORKSPACES in hypr/hyprland.lua); list those on this monitor.
    readonly property var extraIndices: Hyprland.workspaces.values
        .filter(w => w.id > 10 && w.monitor === root.monitor)
        .map(w => w.id)
        .sort((a, b) => a - b)
    readonly property var shownIndices: in_indices.concat(extraIndices)

    WlrLayershell.namespace: "workspace_bar_window"
    screen: in_screen
    anchors {
        left: true
        right: true
        bottom: true
    }
    implicitHeight: 40
    color: "transparent"

    RowLayout {
        anchors.centerIn: parent
        spacing: 10

        Repeater {
            model: root.shownIndices

            // Workspace 1 ("home", tiling) shows a house; the others their number.
            // Gold: shown on this monitor. Light: has windows. Grey: empty.
            // Click to switch to it.
            Pill {
                id: button
                required property int modelData
                readonly property var workspace: Hyprland.workspaces.values.find(w => w.id === modelData) ?? null
                readonly property bool isActive: root.monitor?.activeWorkspace?.id === modelData
                readonly property bool hasWindows: (workspace?.toplevels?.values?.length ?? 0) > 0

                implicitWidth: 75
                implicitHeight: 25
                interactive: true
                // Hyprland >= 0.57 only accepts Lua dispatchers ("workspace N" errors),
                // which is also why HyprlandWorkspace.activate() is not used here.
                onClicked: Hyprland.dispatch("hl.dsp.focus({ workspace = " + modelData + " })")

                BarText {
                    text: button.modelData === 1 ? Theme.icons.home : button.modelData
                    color: button.isActive ? Theme.accent
                        : button.hasWindows ? Theme.text
                        : Theme.muted
                }
            }
        }
    }
}
