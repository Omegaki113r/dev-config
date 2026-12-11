import QtQuick
import QtQuick.Layouts

import Quickshell.Services.Mpris

import "../Components"
import "../Theme"

// Now playing (any app that publishes MPRIS, e.g. a browser playing a video):
// track — artist, with previous / play-pause / next. Click the title to bring
// the player's window up. Hidden when nothing is playing or paused.
Pill {
    id: media

    // Prefer a player that is playing; otherwise one that has a track loaded
    readonly property var player: Mpris.players.values.find(p => p.isPlaying)
        ?? Mpris.players.values.find(p => p.trackTitle) ?? null
    property int maxTextWidth: 260

    visible: player !== null

    component Button: BarText {
        id: button
        property bool enabled: true
        signal activated()
        opacity: enabled ? 1 : 0.4
        MouseArea {
            anchors.fill: parent
            enabled: button.enabled
            cursorShape: Qt.PointingHandCursor
            onClicked: button.activated()
        }
    }

    BarText { text: Theme.icons.music }
    BarText {
        text: (media.player?.trackTitle ?? "") + (media.player?.trackArtist ? " — " + media.player.trackArtist : "")
        color: Theme.text
        elide: Text.ElideRight
        // Rounded up so short titles are not elided by a fraction of a pixel
        Layout.preferredWidth: Math.min(Math.ceil(implicitWidth), media.maxTextWidth)
        MouseArea {
            anchors.fill: parent
            cursorShape: media.player?.canRaise ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: if (media.player?.canRaise) media.player.raise()
        }
    }
    Button {
        text: Theme.icons.previous
        enabled: media.player?.canGoPrevious ?? false
        onActivated: media.player.previous()
    }
    Button {
        text: media.player?.isPlaying ? Theme.icons.pause : Theme.icons.play
        enabled: media.player?.canTogglePlaying ?? false
        onActivated: media.player.togglePlaying()
    }
    Button {
        text: Theme.icons.next
        enabled: media.player?.canGoNext ?? false
        onActivated: media.player.next()
    }
}
