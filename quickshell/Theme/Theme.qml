pragma Singleton

import QtQuick
import Quickshell

// Colours and font shared by every bar, so they are set in one place.
// Colours are Gruvbox dark.
Singleton {
    readonly property color surface: "#282828"   // pill background
    readonly property color accent: "#d79921"    // icons, stats, active workspace
    readonly property color text: "#ebdbb2"      // window title, occupied workspaces
    readonly property color muted: "#928374"     // empty workspaces
    readonly property color separator: "#AAAAAA"

    // Monospaced, so numbers that change (speeds, percentages) keep their width.
    readonly property string fontFamily: "JetBrainsMono Nerd Font"
    readonly property int fontSize: 12
}
