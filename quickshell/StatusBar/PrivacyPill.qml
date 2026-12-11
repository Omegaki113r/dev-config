import QtQuick

import Quickshell.Services.Pipewire

import "../Components"
import "../Theme"

// Shows only while something is recording: a microphone while an app captures
// audio, a screen icon while an app captures video (screen sharing or camera).
Pill {
    id: privacy

    // Capture streams = apps recording. Uses the node type flags, which are known
    // without tracking each node (media.class is not).
    readonly property var captures: Pipewire.nodes.values.filter(n =>
        (n.type & PwNodeType.Stream) && (n.type & PwNodeType.Source))
    readonly property bool micInUse: captures.some(n => n.type & PwNodeType.Audio)
    readonly property bool videoInUse: captures.some(n => n.type & PwNodeType.Video)

    visible: micInUse || videoInUse

    BarText {
        visible: privacy.micInUse
        text: Theme.icons.microphone
        color: Theme.warning
    }
    BarText {
        visible: privacy.videoInUse
        text: Theme.icons.screenShare
        color: Theme.warning
    }
}
