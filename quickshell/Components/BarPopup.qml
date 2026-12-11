import QtQuick
import QtQuick.Layouts

import Quickshell

import "../Theme"

// Card that drops down under a bar pill. Put the content inside it (laid out
// in a column). It stays open while the pointer is over the pill or the card,
// or while keepOpen is true (e.g. during a drag), and closes 0.7 s after the
// pointer leaves. Toggle it by setting `visible` from the pill's click.
// (No click-outside focus grab: with one, the first press inside the popup
// counted as "outside" and closed it.)
PopupWindow {
    id: popup

    required property Item anchorItem
    property bool anchorHovered: false
    property bool keepOpen: false
    property int cardWidth: 280
    default property alias content: column.data

    readonly property int gap: 8         // space between the bar and the card

    anchor.item: anchorItem
    anchor.edges: Edges.Bottom           // hang from the pill's bottom centre...
    anchor.gravity: Edges.Bottom         // ...and open downwards, centred
    color: "transparent"
    implicitWidth: cardWidth
    implicitHeight: card.implicitHeight + gap

    onVisibleChanged: if (visible) openAnimation.restart()

    Timer {
        interval: 700
        running: popup.visible && !hover.hovered && !popup.anchorHovered && !popup.keepOpen
        onTriggered: popup.visible = false
    }

    ParallelAnimation {
        id: openAnimation
        NumberAnimation { target: card; property: "opacity"; from: 0; to: 1; duration: 140 }
        NumberAnimation { target: card; property: "y"; from: 0; to: popup.gap; duration: 180; easing.type: Easing.OutCubic }
    }

    // Whole popup area, including the gap under the bar, counts as "inside"
    HoverHandler { id: hover }

    Rectangle {
        id: card
        y: popup.gap
        width: parent.width
        implicitHeight: column.implicitHeight + 24
        radius: 15
        color: Theme.surface
        border.width: 1
        border.color: Theme.border

        ColumnLayout {
            id: column
            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                margins: 12
            }
            spacing: 8
        }
    }
}
