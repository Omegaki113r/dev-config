import QtQuick

import "../Theme"

// Horizontal slider in the bar's style: thin rounded track, gold fill and a
// round knob that grows while hovered or dragged. Drag, click or scroll on it.
// `value` (0..1) is display-only: bind it, and apply changes in onMoved.
Item {
    id: slider

    property real value: 0
    property bool dimmed: false      // e.g. muted: fill turns grey
    property real step: 0.05         // per scroll notch

    signal moved(real value)

    readonly property real clamped: Math.max(0, Math.min(1, value))
    readonly property bool active: area.containsMouse || area.pressed
    readonly property alias pressed: area.pressed

    implicitWidth: 160
    implicitHeight: 20

    function setFromX(x) {
        moved(Math.max(0, Math.min(1, (x - knob.width / 2) / (width - knob.width))))
    }

    Rectangle {
        id: track
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: 6
        radius: height / 2
        color: Theme.track
    }

    Rectangle {
        id: fill
        anchors.verticalCenter: parent.verticalCenter
        width: knob.x + knob.width / 2
        height: track.height
        radius: track.radius
        color: slider.dimmed ? Theme.muted : Theme.accent
        Behavior on color { ColorAnimation { duration: 150 } }
    }

    Rectangle {
        id: knob
        anchors.verticalCenter: parent.verticalCenter
        x: slider.clamped * (slider.width - width)
        width: 14
        height: 14
        radius: width / 2
        color: Theme.text
        border.width: 2
        border.color: fill.color
        scale: slider.active ? 1.2 : 1.0

        Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
        // Glide on outside changes (scroll, keyboard volume keys) but follow
        // the pointer exactly while dragging
        Behavior on x {
            enabled: !area.pressed
            NumberAnimation { duration: 100; easing.type: Easing.OutCubic }
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        preventStealing: true
        cursorShape: Qt.PointingHandCursor
        onPressed: mouse => slider.setFromX(mouse.x)
        onPositionChanged: mouse => { if (pressed) slider.setFromX(mouse.x) }
        onWheel: wheel => slider.moved(Math.max(0, Math.min(1,
            slider.clamped + (wheel.angleDelta.y > 0 ? slider.step : -slider.step))))
    }
}
