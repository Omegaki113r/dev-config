import QtQuick

import "../Components"
import "../Services"
import "../Theme"

// swaync notifications: bell with the unread count; crossed-out bell in Do Not
// Disturb. Left click: notification panel. Right/middle click: Do Not Disturb.
Pill {
    visible: SwayNC.available
    interactive: true
    onClicked: mouse => {
        if (mouse.button === Qt.LeftButton) SwayNC.togglePanel()
        else SwayNC.toggleDnd()
    }

    BarText {
        text: SwayNC.dnd ? Theme.icons.bellOff : SwayNC.count > 0 ? Theme.icons.bellBadge : Theme.icons.bell
        color: SwayNC.dnd ? Theme.muted : Theme.accent
    }
    BarText {
        visible: SwayNC.count > 0
        text: SwayNC.count
        color: SwayNC.dnd ? Theme.muted : Theme.text
    }
}
