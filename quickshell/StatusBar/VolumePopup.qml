import QtQuick
import QtQuick.Layouts

import Quickshell

import "../Components"
import "../Theme"

// Drop-down under the audio pill: output device name, mute button, volume
// slider and percentage. Closes on Esc; click-outside closing is done by the
// HyprlandFocusGrab next to it in StatusBar.qml (grabFocus only works when the
// popup is opened by real pointer input, and is not needed on Hyprland).
PopupWindow {
    id: popup

    required property Item anchorItem
    required property var sink          // PwNode (default audio sink), may be null
    required property string icon       // current output icon from the bar
    readonly property var audio: sink?.audio ?? null

    anchor.item: anchorItem
    anchor.edges: Edges.Bottom           // hang from the pill's bottom centre...
    anchor.gravity: Edges.Bottom         // ...and open downwards, centred
    color: "transparent"

    readonly property int gap: 8         // space between the bar and the card
    implicitWidth: 280
    implicitHeight: card.implicitHeight + gap

    onVisibleChanged: if (visible) openAnimation.restart()

    ParallelAnimation {
        id: openAnimation
        NumberAnimation { target: card; property: "opacity"; from: 0; to: 1; duration: 140 }
        NumberAnimation { target: card; property: "y"; from: 0; to: popup.gap; duration: 180; easing.type: Easing.OutCubic }
    }

    Rectangle {
        id: card
        y: popup.gap
        width: parent.width
        implicitHeight: content.implicitHeight + 24
        radius: 15
        color: Theme.surface
        border.width: 1
        border.color: Theme.border

        focus: true
        Keys.onEscapePressed: popup.visible = false

        ColumnLayout {
            id: content
            anchors {
                fill: parent
                margins: 12
            }
            spacing: 8

            // Output device
            BarText {
                Layout.fillWidth: true
                text: popup.sink?.description || popup.sink?.nickname || popup.sink?.name || "No audio output"
                color: Theme.muted
                elide: Text.ElideRight
            }

            RowLayout {
                spacing: 10

                // Mute toggle
                BarText {
                    text: popup.icon
                    font.pixelSize: Theme.fontSize + 4
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: if (popup.audio) popup.audio.muted = !popup.audio.muted
                    }
                }

                BarSlider {
                    Layout.fillWidth: true
                    value: popup.audio?.volume ?? 0
                    dimmed: popup.audio?.muted ?? false
                    onMoved: v => {
                        if (!popup.audio) return
                        popup.audio.volume = v
                        if (v > 0 && popup.audio.muted) popup.audio.muted = false
                    }
                }

                BarText {
                    text: String(Math.round((popup.audio?.volume ?? 0) * 100)).padStart(3) + "%"
                    color: Theme.text
                }
            }
        }
    }
}
